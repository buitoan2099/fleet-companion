import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/connection/bloc/connection_state.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'package:fleet_companion/features/connection/bloc/connection_state.dart';

/// Màn Kết nối xe: giữ lựa chọn nguồn + kịch bản / thiết bị BLE, gọi
/// connect / disconnect. Trạng thái kết nối thật lấy từ
/// [VehicleRepository.watchConnection].
///
/// Cubit (không Bloc): chỉ có hàm người dùng gọi + stream; bấm "Kết nối"
/// 2 lần đã được repository chặn, "Quét lại" bị khoá khi đang quét.
@injectable
class ConnectionCubit extends Cubit<ConnectionScreenState> {
  ConnectionCubit(VehicleRepository repository)
    : _repository = repository,
      super(
        _merge(
          ConnectionScreenState(
            lastDevice: repository.lastBleDevice,
            selectedDeviceId: repository.lastBleDevice?.id,
          ),
          repository.connection,
        ),
      ) {
    _sub = _repository.watchConnection().listen(_onConnection);
  }

  /// Native tự dừng quét sau ngần này; Dart hẹn giờ cùng độ dài để tắt
  /// thanh tiến trình (native không báo "đã dừng").
  static const scanTimeout = Duration(seconds: 15);

  final VehicleRepository _repository;
  late final StreamSubscription<VehicleConnection> _sub;
  StreamSubscription<List<BleDevice>>? _devicesSub;
  Timer? _scanTimer;

  bool get _editable => state.connection is VehicleDisconnected;

  void selectSource(VehicleSourceType source) {
    if (!_editable || source == state.source) return;
    emit(state.copyWith(source: source));
    if (source == VehicleSourceType.ble) {
      unawaited(checkBluetooth());
    } else {
      unawaited(_stopScan());
    }
  }

  void selectScenario(DrivingScenario scenario) {
    if (_editable) emit(state.copyWith(scenario: scenario));
  }

  void selectDevice(String id) {
    if (_editable) emit(state.copyWith(selectedDeviceId: id));
  }

  /// Kiểm lại Bluetooth (mở tab, quay lại từ Cài đặt). Vừa sẵn sàng mà chưa
  /// có thiết bị nào → tự quét.
  Future<void> checkBluetooth() async {
    if (state.source != VehicleSourceType.ble || !_editable) return;
    final result = await _repository.bluetoothStatus();
    if (isClosed) return;
    final status = switch (result) {
      Ok(:final value) => value,
      Err() => BluetoothStatus.unsupported,
    };
    emit(state.copyWith(bluetooth: status));
    if (status == BluetoothStatus.on && !state.scanning) {
      if (state.devices.isEmpty) await scan();
    } else if (status != BluetoothStatus.on) {
      await _stopScan();
    }
  }

  /// Hỏi quyền Bluetooth rồi kiểm lại (được cấp → tự quét).
  Future<void> allowBluetooth() async {
    await _repository.requestBluetoothPermission();
    await checkBluetooth();
  }

  Future<void> openSettings() async {
    await _repository.openAppSettings();
  }

  /// Quét [scanTimeout]. Đang quét → bỏ qua: Android chặn app bắt đầu quét
  /// quá 5 lần / 30 s (quét im lặng không ra kết quả, không báo lỗi).
  Future<void> scan() async {
    if (state.scanning || !_editable) return;
    _devicesSub ??= _repository.watchBleDevices().listen(_onDevices);
    emit(state.copyWith(scanning: true));
    final result = await _repository.startBleScan();
    if (isClosed) return;
    switch (result) {
      case Ok():
        _scanTimer?.cancel();
        _scanTimer = Timer(scanTimeout, () {
          if (!isClosed) emit(state.copyWith(scanning: false));
        });
      case Err(:final failure):
        emit(
          state.copyWith(
            scanning: false,
            bluetooth: switch (failure) {
              BluetoothOffFailure() => BluetoothStatus.off,
              PermissionFailure() => BluetoothStatus.unauthorized,
              NotSupportedFailure() => BluetoothStatus.unsupported,
              _ => state.bluetooth,
            },
          ),
        );
    }
  }

  /// Thành công / lỗi đều về qua stream → không cần đọc `Result` ở đây.
  Future<void> connect() async {
    if (!state.canConnect) return;
    final ble = state.source == VehicleSourceType.ble;
    // Đang quét làm kết nối GATT chậm / lỗi trên nhiều máy Android.
    if (ble) await _stopScan();
    await _repository.connect(
      source: state.source,
      scenario: state.scenario,
      deviceId: ble ? state.selectedDeviceId : null,
    );
  }

  Future<void> disconnect() async {
    await _repository.disconnect();
  }

  void _onDevices(List<BleDevice> devices) {
    if (!isClosed) emit(state.copyWith(devices: devices));
  }

  Future<void> _stopScan() async {
    _scanTimer?.cancel();
    if (!state.scanning) return;
    if (!isClosed) emit(state.copyWith(scanning: false));
    await _repository.stopBleScan();
  }

  void _onConnection(VehicleConnection connection) {
    if (isClosed) return;
    emit(_merge(state, connection));
    // Kết nối BLE thành công → lưu làm "đã dùng".
    if (connection is VehicleConnected &&
        connection.source == VehicleSourceType.ble) {
      emit(state.copyWith(lastDevice: _repository.lastBleDevice));
    }
  }

  /// Đang / đã kết nối → hiện đúng nguồn + kịch bản đang dùng.
  static ConnectionScreenState _merge(
    ConnectionScreenState state,
    VehicleConnection connection,
  ) => switch (connection) {
    VehicleConnecting(:final source, :final scenario) ||
    VehicleConnected(:final source, :final scenario) => state.copyWith(
      connection: connection,
      source: source,
      scenario: scenario,
    ),
    VehicleDisconnected() => state.copyWith(connection: connection),
  };

  @override
  Future<void> close() async {
    _scanTimer?.cancel();
    if (state.scanning) await _repository.stopBleScan();
    await _devicesSub?.cancel();
    await _sub.cancel();
    await super.close();
  }
}
