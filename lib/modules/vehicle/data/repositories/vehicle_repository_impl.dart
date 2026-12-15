import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/vehicle/data/mappers/vehicle_link_mappers.dart';
import 'package:fleet_companion/modules/vehicle/domain/entities/ble_device.dart';
import 'package:fleet_companion/modules/vehicle/domain/entities/telemetry.dart';
import 'package:fleet_companion/modules/vehicle/domain/entities/vehicle_connection.dart';
import 'package:fleet_companion/modules/vehicle/domain/entities/vehicle_enums.dart';
import 'package:fleet_companion/modules/vehicle/domain/repositories/vehicle_repository.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:fleet_companion/shared/storage/shared_prefs_store.dart';
import 'package:injectable/injectable.dart';
import 'package:vehicle_link/vehicle_link.dart' as link;

/// Cài đặt [VehicleRepository] bằng plugin `vehicle_link`, **giữ** trạng thái
/// kết nối cho cả app.
///
/// `guardNative` đổi `PlatformException` (NOT_CONNECTED, NOT_SUPPORTED…) sang
/// [Failure]; lớp trên chỉ thấy [Result].
@LazySingleton(as: VehicleRepository)
class VehicleRepositoryImpl implements VehicleRepository {
  VehicleRepositoryImpl(this._client, this._store) {
    _nativeSub = _client.connectionChanges.listen(_onNativeEvent);
    // Hot restart: phía Dart mới tinh nhưng native có thể vẫn đang kết nối từ
    // phiên trước → ngắt để hai bên cùng bắt đầu "chưa kết nối".
    unawaited(guardNative(_client.disconnect));
  }

  final link.VehicleLinkClient _client;
  final KeyValueStore _store;

  static const _kLastDeviceId = 'vehicle.lastBleDevice.id';
  static const _kLastDeviceName = 'vehicle.lastBleDevice.name';
  late final StreamSubscription<link.ConnectionEvent> _nativeSub;
  final _changes = StreamController<VehicleConnection>.broadcast();

  VehicleConnection _state = const VehicleConnection.disconnected();

  /// Lần connected gần nhất – native tự kết nối lại (BLE) thì khôi phục y hệt.
  VehicleConnected? _lastConnected;

  /// Tăng mỗi lần connect / disconnect. Lần connect chạy xong mà thấy số đã
  /// đổi → có disconnect chen vào giữa → kết quả đó lỗi thời, bỏ.
  int _generation = 0;

  @override
  VehicleConnection get connection => _state;

  /// `Stream.multi`: mỗi người nghe có controller riêng → phát được trạng thái
  /// hiện tại cho riêng người vừa nghe (broadcast không nhớ giá trị cuối).
  @override
  Stream<VehicleConnection> watchConnection() => Stream.multi((controller) {
    controller.add(_state);
    final sub = _changes.stream.listen(
      controller.add,
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.onCancel = sub.cancel;
  });

  @override
  Future<Result<Unit>> connect({
    VehicleSourceType source = VehicleSourceType.simulator,
    DrivingScenario scenario = DrivingScenario.city,
    String? deviceId,
  }) async {
    if (_state is! VehicleDisconnected) return const Ok(unit);
    _lastConnected = null; // kết nối mới → bỏ "kết nối lại" của lần trước
    final generation = ++_generation;
    _emit(VehicleConnection.connecting(source: source, scenario: scenario));

    final result = await guardNative(() async {
      await _client.connect(
        source: source.toLink(),
        scenario: scenario.toLink(),
        deviceId: deviceId,
      );
      return (await _client.getVehicleInfo()).toEntity();
    });

    if (generation != _generation) {
      // disconnect() đã chen vào: native có thể vừa kết nối xong → ngắt lại.
      await guardNative(_client.disconnect);
      return const Err(CancelledFailure());
    }

    switch (result) {
      case Ok(:final value):
        final connected = VehicleConnected(
          source: source,
          scenario: scenario,
          info: value,
        );
        if (source == VehicleSourceType.ble && deviceId != null) {
          // Lưu trước khi phát: người nghe connected đọc được ngay.
          // BLE: native đặt `model` = tên quảng bá của thiết bị.
          await _saveLastDevice(deviceId, value.model);
        }
        if (generation != _generation) return const Err(CancelledFailure());
        _lastConnected = connected;
        _emit(connected);
        return const Ok(unit);
      case Err(:final failure):
        // connect có thể đã thành công, chỉ getVehicleInfo lỗi → native vẫn
        // giữ nguồn. Ngắt để Dart và native khớp nhau.
        await guardNative(_client.disconnect);
        _emit(VehicleConnection.disconnected(failure: failure));
        return Err(failure);
    }
  }

  @override
  Future<Result<Unit>> disconnect() {
    _generation++; // huỷ lần connect đang chạy (nếu có)
    _lastConnected = null;
    _emit(const VehicleConnection.disconnected());
    return guardNative(() async {
      await _client.disconnect();
      return unit;
    });
  }

  @override
  Stream<Telemetry> watchTelemetry() =>
      _client.telemetry.map((s) => s.toEntity());

  @override
  Future<Result<Telemetry>> readTelemetry() async {
    final result = await guardNative(
      () async => (await _client.readTelemetry()).toEntity(),
    );
    // Native mất nguồn mà không kịp báo → lần đọc kế tiếp phát hiện.
    if (result case Err(failure: NotConnectedFailure())
        when _state is VehicleConnected) {
      _emit(const VehicleConnection.disconnected(lost: true));
    }
    return result;
  }

  /// Native báo kết nối đổi:
  /// - mất kết nối khi đang connected → `disconnected(lost: …)`;
  /// - `connected = true` sau khi mất (BLE tự kết nối lại) → khôi phục lần
  ///   connected trước. `connected = true` lúc khác bỏ qua: [connect] tự chuyển
  ///   sang connected sau khi đã có thông tin xe.
  void _onNativeEvent(link.ConnectionEvent event) {
    if (event.connected) {
      final last = _lastConnected;
      if (last != null) {
        if (_state case VehicleDisconnected(lost: true)) _emit(last);
      }
      return;
    }
    if (_state is! VehicleConnected) return;
    final byUser = event.reason == 'user';
    if (byUser) _lastConnected = null;
    _emit(VehicleConnection.disconnected(lost: !byUser));
  }

  // ---- Bluetooth ----

  @override
  Future<Result<BluetoothStatus>> bluetoothStatus() =>
      guardNative(() async => (await _client.bluetoothState()).toEntity());

  @override
  Future<Result<bool>> requestBluetoothPermission() =>
      guardNative(_client.requestBluetoothPermission);

  @override
  Future<Result<Unit>> startBleScan({
    Duration timeout = const Duration(seconds: 15),
  }) => guardNative(() async {
    await _client.startBleScan(timeout: timeout);
    return unit;
  });

  @override
  Future<Result<Unit>> stopBleScan() => guardNative(() async {
    await _client.stopBleScan();
    return unit;
  });

  @override
  Stream<List<BleDevice>> watchBleDevices() => _client.bleDevices.map(
    (list) => List.unmodifiable(list.map((d) => d.toEntity())),
  );

  @override
  LastBleDevice? get lastBleDevice {
    final id = _store.getString(_kLastDeviceId);
    if (id == null) return null;
    return (id: id, name: _store.getString(_kLastDeviceName));
  }

  Future<void> _saveLastDevice(String id, String name) async {
    await _store.setString(_kLastDeviceId, id);
    await _store.setString(_kLastDeviceName, name);
  }

  @override
  Future<Result<Unit>> openAppSettings() => guardNative(() async {
    await _client.openAppSettings();
    return unit;
  });

  void _emit(VehicleConnection next) {
    if (next == _state) return;
    _state = next;
    _changes.add(next);
  }

  /// Singleton sống cả app nên app không gọi; test gọi để dọn.
  /// Không dùng `@disposeMethod`: đăng ký `as: VehicleRepository` → code sinh
  /// gọi `dispose()` trên interface (không có) → lỗi biên dịch.
  Future<void> dispose() async {
    await _nativeSub.cancel();
    await _changes.close();
  }

  @override
  Future<Result<Unit>> setTelemetryPeriod(int periodMs) {
    return guardNative(() async {
      await _client.setTelemetryPeriod(periodMs);
      return unit;
    });
  }
}
