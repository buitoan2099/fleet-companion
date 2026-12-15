import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'connection_state.freezed.dart';

/// Tên `ConnectionScreenState` (không phải `ConnectionState`): Flutter đã có
/// enum `ConnectionState` (FutureBuilder) – trùng tên → lỗi "ambiguous import".
@freezed
abstract class ConnectionScreenState with _$ConnectionScreenState {
  const factory ConnectionScreenState({
    /// Lựa chọn trên màn (chỉ đổi được khi chưa kết nối).
    @Default(VehicleSourceType.simulator) VehicleSourceType source,
    @Default(DrivingScenario.city) DrivingScenario scenario,

    /// Trạng thái thật – lấy từ repository, không tự đặt.
    @Default(VehicleConnection.disconnected()) VehicleConnection connection,

    // ---- Tab Bluetooth ----

    /// `null`: chưa kiểm (chưa mở tab Bluetooth).
    BluetoothStatus? bluetooth,
    @Default(false) bool scanning,
    @Default(<BleDevice>[]) List<BleDevice> devices,
    String? selectedDeviceId,

    /// Thiết bị kết nối thành công lần trước – hiện ở nhóm "Đã dùng" kể cả
    /// khi chưa thấy trong lần quét này.
    LastBleDevice? lastDevice,
  }) = _ConnectionScreenState;

  const ConnectionScreenState._();

  /// Nút "Kết nối" bấm được: simulator luôn được; BLE cần đã chọn thiết bị.
  bool get canConnect =>
      source == VehicleSourceType.simulator || selectedDeviceId != null;
}
