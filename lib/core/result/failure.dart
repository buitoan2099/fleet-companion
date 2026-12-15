/// Các loại lỗi của app. Dart thuần – domain dùng được.
///
/// Lỗi từ mọi nguồn (plugin native, API, database) được "dịch" sang [Failure]
/// ngay ở lớp data (xem `failure_mapper.dart`). UI dịch [Failure] sang câu
/// cho người dùng (xem `failure_message.dart`).
library;

// ============================================================================
// Failure
// ============================================================================

/// Lỗi đã được phân loại. `sealed` → `switch` thiếu loại nào trình biên dịch báo.
///
/// Không chứa câu thông báo cho người dùng: UI tự dịch sang chuỗi l10n
/// (xem `failure_message.dart`), lớp data không phụ thuộc ngôn ngữ.
sealed class Failure {
  const Failure();

  /// Có nên thử lại không. Hàng đợi đồng bộ dùng để quyết định retry + backoff.
  bool get isRetryable => false;
}

// ---- Native (plugin) ----

/// Chưa kết nối xe (`NOT_CONNECTED` từ Kotlin/Swift).
final class NotConnectedFailure extends Failure {
  const NotConnectedFailure();

  @override
  String toString() => 'NotConnectedFailure()';
}

/// Tính năng native chưa hỗ trợ (`NOT_SUPPORTED`, ví dụ BLE).
final class NotSupportedFailure extends Failure {
  const NotSupportedFailure([this.detail]);

  final String? detail;

  @override
  String toString() => 'NotSupportedFailure($detail)';
}

/// Chưa được cấp quyền (vị trí, thông báo, Bluetooth...).
final class PermissionFailure extends Failure {
  const PermissionFailure([this.permission]);

  final String? permission;

  @override
  String toString() => 'PermissionFailure($permission)';
}

/// Dịch vụ vị trí (GPS) của máy đang tắt (`GPS_OFF`).
final class LocationServiceOffFailure extends Failure {
  const LocationServiceOffFailure();

  @override
  String toString() => 'LocationServiceOffFailure()';
}

/// Đã có chuyến đang ghi, không bắt đầu chuyến mới (`TRIP_ACTIVE`).
final class TripActiveFailure extends Failure {
  const TripActiveFailure();

  @override
  String toString() => 'TripActiveFailure()';
}

/// Bluetooth của máy đang tắt (`BLUETOOTH_OFF`).
final class BluetoothOffFailure extends Failure {
  const BluetoothOffFailure();

  @override
  String toString() => 'BluetoothOffFailure()';
}

/// Thiết bị BLE không phải bộ đọc OBD / không trả lời lệnh ELM327
/// (`DEVICE_INCOMPATIBLE`).
final class DeviceIncompatibleFailure extends Failure {
  const DeviceIncompatibleFailure();

  @override
  String toString() => 'DeviceIncompatibleFailure()';
}

/// Bộ đọc OBD trả lời nhưng xe không (`VEHICLE_NOT_RESPONDING`): thường do
/// chưa bật khoá điện. Bật rồi thử lại là được.
final class VehicleNotRespondingFailure extends Failure {
  const VehicleNotRespondingFailure();

  @override
  bool get isRetryable => true;

  @override
  String toString() => 'VehicleNotRespondingFailure()';
}

/// Lỗi native khác, giữ nguyên code để log / Crashlytics.
final class NativeFailure extends Failure {
  const NativeFailure(this.code, [this.detail]);

  final String code;
  final String? detail;

  @override
  String toString() => 'NativeFailure($code, $detail)';
}

// ---- Mạng / API ----

/// Không có mạng / không tới được server.
final class NoInternetFailure extends Failure {
  const NoInternetFailure();

  @override
  bool get isRetryable => true;

  @override
  String toString() => 'NoInternetFailure()';
}

/// Hết thời gian chờ (connect / send / receive).
final class TimeoutFailure extends Failure {
  const TimeoutFailure();

  @override
  bool get isRetryable => true;

  @override
  String toString() => 'TimeoutFailure()';
}

/// 401: token hết hạn / không hợp lệ → đăng nhập lại.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();

  @override
  String toString() => 'UnauthorizedFailure()';
}

/// 5xx: lỗi phía server, thử lại sau có thể thành công.
final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode, [this.serverMessage]);

  final int statusCode;
  final String? serverMessage;

  @override
  bool get isRetryable => true;

  @override
  String toString() => 'ServerFailure($statusCode, $serverMessage)';
}

/// 4xx khác (400, 404, 409, 422...): request sai, gửi lại y hệt cũng vô ích.
final class RequestFailure extends Failure {
  const RequestFailure(this.statusCode, [this.serverMessage]);

  final int statusCode;

  /// Câu server trả về (nếu có). Chỉ hiện cho người dùng khi server đảm bảo
  /// đã dịch sẵn; mặc định UI dùng chuỗi l10n.
  final String? serverMessage;

  @override
  String toString() => 'RequestFailure($statusCode, $serverMessage)';
}

/// Request bị huỷ chủ động (người dùng rời màn hình...). Thường không cần báo lỗi.
final class CancelledFailure extends Failure {
  const CancelledFailure();

  @override
  String toString() => 'CancelledFailure()';
}

// ---- Local ----

/// Lỗi đọc/ghi database, file, secure storage.
final class StorageFailure extends Failure {
  const StorageFailure([this.detail]);

  final String? detail;

  @override
  String toString() => 'StorageFailure($detail)';
}

// ---- Sinh trắc học ----

/// Lý do không xác thực được bằng sinh trắc học (người dùng huỷ → [CancelledFailure]).
enum BiometricFailureReason {
  /// Máy không có phần cứng / tạm thời không dùng được.
  unavailable,

  /// Máy chưa cài vân tay / khuôn mặt (hoặc chưa đặt mã khoá màn hình).
  notEnrolled,

  /// Sai quá nhiều lần, hệ điều hành tạm khoá sinh trắc học.
  lockedOut,
}

final class BiometricFailure extends Failure {
  const BiometricFailure(this.reason);

  final BiometricFailureReason reason;

  @override
  String toString() => 'BiometricFailure($reason)';
}

// ---- Khác ----

/// Lỗi chưa phân loại. Giữ lại error + stackTrace để ghi Crashlytics.
final class UnknownFailure extends Failure {
  const UnknownFailure(this.error, [this.stackTrace]);

  final Object error;
  final StackTrace? stackTrace;

  @override
  String toString() => 'UnknownFailure($error)';
}
