/// Mã lỗi native trả về trong `PlatformException.code` khi gọi
/// [VehicleLinkClient].
///
/// Nguồn chuẩn của danh sách mã: Kotlin (`ErrorCode.kt`) và Swift
/// (`ErrorCode.swift`) phải khai báo đúng các giá trị này –
/// `test/error_code_test.dart` kiểm tra ba nơi khớp nhau.
/// Hàm nào có thể ném mã nào: xem comment `Lỗi:` của hàm đó.
abstract final class VehicleLinkErrorCode {
  /// Đọc dữ liệu xe (`getVehicleInfo`, `readTelemetry`) khi chưa kết nối.
  static const notConnected = 'NOT_CONNECTED';

  /// BLE: không nối được thiết bị (thiếu `deviceId`, hết 10 s chờ kết nối).
  static const connectFailed = 'CONNECT_FAILED';

  /// Nguồn dữ liệu chưa được hỗ trợ trên máy này.
  static const notSupported = 'NOT_SUPPORTED';

  /// Thiếu quyền native cần cho thao tác (vd chưa có quyền vị trí khi bắt đầu
  /// chuyến). Thiếu quyền Bluetooth: `message` = `'bluetooth'`.
  static const permissionDenied = 'PERMISSION_DENIED';

  /// Dịch vụ định vị của máy đang tắt.
  static const gpsOff = 'GPS_OFF';

  /// Đang có chuyến được ghi (bắt đầu / ghi tiếp lần nữa, hoặc xoá journal
  /// của chuyến đang ghi).
  static const tripActive = 'TRIP_ACTIVE';

  /// Ghi tiếp khi không có chuyến gián đoạn nào.
  static const noTrip = 'NO_TRIP';

  /// Hệ điều hành không cho chạy việc ghi (vd Android chặn foreground service
  /// khi app ở nền). `message` chứa lỗi gốc.
  static const startFailed = 'START_FAILED';

  /// Android: xin quyền khi plugin chưa gắn với Activity.
  static const noActivity = 'NO_ACTIVITY';

  /// Android: đang chờ kết quả một lần xin quyền khác.
  static const requestInProgress = 'REQUEST_IN_PROGRESS';

  /// BLE: Bluetooth của máy đang tắt (quét / kết nối).
  static const bluetoothOff = 'BLUETOOTH_OFF';

  /// BLE: thiết bị không phải bộ đọc OBD dùng được – không có cặp
  /// characteristic ghi + notify, hoặc không trả lời như ELM327.
  static const deviceIncompatible = 'DEVICE_INCOMPATIBLE';

  /// BLE: bộ đọc OBD nối được nhưng xe không trả lời (`NO DATA`,
  /// `UNABLE TO CONNECT`, `SEARCHING...` quá 6 s, hoặc thiếu cả PID tốc độ
  /// lẫn vòng tua) – thường do xe chưa nổ máy / chưa bật khoá điện.
  static const vehicleNotResponding = 'VEHICLE_NOT_RESPONDING';
}
