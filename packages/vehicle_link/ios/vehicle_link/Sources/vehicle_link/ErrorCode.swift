/// Mã lỗi gửi về Dart qua `PigeonError(code: …)`.
///
/// Phải khớp `VehicleLinkErrorCode` (lib/src/vehicle_link_error_code.dart) và
/// `ErrorCode.kt` – `test/error_code_test.dart` kiểm tra. Ý nghĩa từng mã ghi ở
/// bản Dart. Không gõ chuỗi mã trực tiếp trong `PigeonError(…)`.
/// (NO_ACTIVITY, REQUEST_IN_PROGRESS chỉ Android dùng – vẫn khai báo cho đủ bộ.)
enum ErrorCode {
    static let notConnected = "NOT_CONNECTED"
    static let connectFailed = "CONNECT_FAILED"
    static let notSupported = "NOT_SUPPORTED"
    static let permissionDenied = "PERMISSION_DENIED"
    static let gpsOff = "GPS_OFF"
    static let tripActive = "TRIP_ACTIVE"
    static let noTrip = "NO_TRIP"
    static let startFailed = "START_FAILED"
    static let noActivity = "NO_ACTIVITY"
    static let requestInProgress = "REQUEST_IN_PROGRESS"
    static let bluetoothOff = "BLUETOOTH_OFF"
    static let deviceIncompatible = "DEVICE_INCOMPATIBLE"
    static let vehicleNotResponding = "VEHICLE_NOT_RESPONDING"
}
