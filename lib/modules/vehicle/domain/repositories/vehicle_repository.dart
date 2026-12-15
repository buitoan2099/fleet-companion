import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/vehicle/domain/entities/ble_device.dart';
import 'package:fleet_companion/modules/vehicle/domain/entities/telemetry.dart';
import 'package:fleet_companion/modules/vehicle/domain/entities/vehicle_connection.dart';
import 'package:fleet_companion/modules/vehicle/domain/entities/vehicle_enums.dart';

/// Kết nối và đọc dữ liệu xe. Mọi lỗi trả về dạng [Err] với [Failure],
/// không ném exception.
///
/// Repository **giữ** trạng thái kết nối: mọi màn cùng thấy một trạng thái.
abstract interface class VehicleRepository {
  /// Trạng thái hiện tại (đọc đồng bộ, vd làm state đầu của Cubit).
  VehicleConnection get connection;

  /// Phát **ngay** trạng thái hiện tại khi bắt đầu nghe, sau đó mọi thay đổi.
  Stream<VehicleConnection> watchConnection();

  /// Kết nối rồi lấy thông tin xe. Kết quả cũng phản ánh vào [connection].
  /// Đang `connecting` / `connected` → bỏ qua, trả `Ok`.
  ///
  /// [deviceId]: bắt buộc khi [source] là BLE (id trong [watchBleDevices]).
  /// BLE thành công → lưu làm [lastBleDevice].
  Future<Result<Unit>> connect({
    VehicleSourceType source = VehicleSourceType.simulator,
    DrivingScenario scenario = DrivingScenario.city,
    String? deviceId,
  });

  /// Ngắt. Gọi lúc đang `connecting` → huỷ lần kết nối đó.
  Future<Result<Unit>> disconnect();

  /// Phát telemetry **ngay** khi bắt đầu nghe, sau đó mọi thay đổi.
  /// Ngắt kết nối → stream đóng.
  Stream<Telemetry> watchTelemetry();

  Future<Result<Telemetry>> readTelemetry();

  // ---- Bluetooth ----

  Future<Result<BluetoothStatus>> bluetoothStatus();

  /// Hỏi quyền Bluetooth. `Ok(false)`: bị từ chối (có thể vĩnh viễn → chỉ còn
  /// [openAppSettings]).
  Future<Result<bool>> requestBluetoothPermission();

  /// Quét trong [timeout] rồi native tự dừng; kết quả qua [watchBleDevices].
  /// Bluetooth tắt / thiếu quyền → `Err`.
  Future<Result<Unit>> startBleScan({
    Duration timeout = const Duration(seconds: 15),
  });

  Future<Result<Unit>> stopBleScan();

  /// Danh sách thiết bị thấy được (cả danh sách mỗi lần, tối đa ~1 lần/giây).
  Stream<List<BleDevice>> watchBleDevices();

  /// Thiết bị BLE kết nối thành công gần nhất, `null` nếu chưa có.
  LastBleDevice? get lastBleDevice;

  Future<Result<Unit>> openAppSettings();

  /// Đặt chu kỳ telemetry (ms). Native kẹp vào [100, 2000]; đang tick thì đổi ngay.
  Future<Result<Unit>> setTelemetryPeriod(int periodMs);
}
