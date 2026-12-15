import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:flutter/services.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:vehicle_link/vehicle_link.dart';

/// "Dịch" exception của từng nguồn sang [Failure]. Chỉ dùng ở lớp **data**
/// (repository impl / datasource) – domain và UI không import file này.

// ============================================================================
// API (Dio)
// ============================================================================

Failure failureFromDio(DioException e) {
  return switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const TimeoutFailure(),
    DioExceptionType.connectionError => const NoInternetFailure(),
    DioExceptionType.cancel => const CancelledFailure(),
    DioExceptionType.badResponse => _failureFromStatus(e.response),
    DioExceptionType.unknown when e.error is SocketException =>
      const NoInternetFailure(),
    _ => UnknownFailure(e, e.stackTrace),
  };
}

Failure _failureFromStatus(Response<dynamic>? response) {
  final status = response?.statusCode ?? 0;
  final message = _serverMessage(response?.data);
  return switch (status) {
    401 => const UnauthorizedFailure(),
    final int code when code >= 500 => ServerFailure(code, message),
    final int code => RequestFailure(code, message),
  };
}

/// Lấy câu lỗi từ body server một cách an toàn, chấp nhận các dạng:
/// `"text"`, `{"message": "..."}`, `{"error": {"message": "..."}}`.
/// Không bao giờ ném lỗi (body có thể là List, null, số...).
String? _serverMessage(Object? data) {
  if (data is String) return data.trim().isEmpty ? null : data;
  if (data is Map) {
    final direct = data['message'];
    if (direct is String && direct.isNotEmpty) return direct;
    final error = data['error'];
    if (error is Map && error['message'] is String) {
      return error['message'] as String;
    }
    if (error is String && error.isNotEmpty) return error;
  }
  return null;
}

// ============================================================================
// Native (plugin)
// ============================================================================

/// Mã lỗi native: [VehicleLinkErrorCode] (plugin giữ ba bản Dart / Kotlin /
/// Swift khớp nhau). Mã mới cần câu riêng → thêm nhánh ở đây.
Failure failureFromPlatform(PlatformException e) {
  return switch (e.code) {
    VehicleLinkErrorCode.notConnected => const NotConnectedFailure(),
    VehicleLinkErrorCode.notSupported => NotSupportedFailure(e.message),
    VehicleLinkErrorCode.permissionDenied => PermissionFailure(e.message),
    VehicleLinkErrorCode.gpsOff => const LocationServiceOffFailure(),
    VehicleLinkErrorCode.tripActive => const TripActiveFailure(),
    VehicleLinkErrorCode.bluetoothOff => const BluetoothOffFailure(),
    VehicleLinkErrorCode.deviceIncompatible =>
      const DeviceIncompatibleFailure(),
    VehicleLinkErrorCode.vehicleNotResponding =>
      const VehicleNotRespondingFailure(),
    // START_FAILED (Android không cho chạy service khi app ở nền), NO_ACTIVITY,
    // REQUEST_IN_PROGRESS, CONNECT_FAILED: người dùng chỉ cần "thử lại" →
    // NativeFailure.
    // Pigeon: native chưa setUp / chưa build lại → không có ai trả lời
    'channel-error' => NativeFailure(e.code, e.message),
    _ => NativeFailure(e.code, e.message),
  };
}

// ============================================================================
// Sinh trắc học (local_auth)
// ============================================================================

/// Người dùng / hệ thống huỷ, hoặc người dùng chọn "dùng mật khẩu" trên hộp
/// thoại hệ điều hành → [CancelledFailure] (UI không báo lỗi, ở lại ô mật khẩu);
/// lỗi cần báo → [BiometricFailure] theo lý do.
/// Liệt kê đủ mã (không dùng `_`): plugin thêm mã mới → báo lỗi biên dịch.
Failure failureFromLocalAuth(LocalAuthExceptionCode code) => switch (code) {
  LocalAuthExceptionCode.userCanceled ||
  LocalAuthExceptionCode.systemCanceled ||
  LocalAuthExceptionCode.timeout ||
  LocalAuthExceptionCode.authInProgress ||
  LocalAuthExceptionCode.userRequestedFallback => const CancelledFailure(),
  LocalAuthExceptionCode.noBiometricsEnrolled ||
  LocalAuthExceptionCode.noCredentialsSet => const BiometricFailure(
    BiometricFailureReason.notEnrolled,
  ),
  LocalAuthExceptionCode.temporaryLockout ||
  LocalAuthExceptionCode.biometricLockout => const BiometricFailure(
    BiometricFailureReason.lockedOut,
  ),
  LocalAuthExceptionCode.uiUnavailable ||
  LocalAuthExceptionCode.noBiometricHardware ||
  LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
  LocalAuthExceptionCode.deviceError ||
  LocalAuthExceptionCode.unknownError => const BiometricFailure(
    BiometricFailureReason.unavailable,
  ),
};

// ============================================================================
// Bọc lời gọi
// ============================================================================

/// Gọi API, đổi [DioException] sang [Failure]; body sai dạng → [UnknownFailure].
///
/// Cố ý **không** bắt lỗi khác (TypeError, lỗi parse JSON do code sai...):
/// lỗi lập trình phải lộ ra để sửa và để Crashlytics ghi lại, không bị giấu
/// thành "lỗi mạng".
Future<Result<T>> guardApi<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on DioException catch (e) {
    return Err(failureFromDio(e));
  } on CheckedFromJsonException catch (e, st) {
    // Body sai dạng (thiếu field, sai kiểu) – build.yaml bật `checked: true`.
    // Thành Failure để Cubit trả lại trạng thái, không ném lên UI làm kẹt màn.
    return Err(UnknownFailure(e, st));
  } on FormatException catch (e, st) {
    return Err(UnknownFailure(e, st));
  }
}

/// Gọi plugin native, đổi [PlatformException] sang [Failure].
Future<Result<T>> guardNative<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on PlatformException catch (e) {
    return Err(failureFromPlatform(e));
  }
}

/// Gọi `local_auth`, đổi [LocalAuthException] (và [PlatformException] lọt ra
/// từ plugin) sang [Failure].
Future<Result<T>> guardBiometric<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on LocalAuthException catch (e) {
    return Err(failureFromLocalAuth(e.code));
  } on PlatformException catch (e) {
    return Err(failureFromPlatform(e));
  }
}

/// Truy vấn database (Drift), đổi lỗi DB sang [StorageFailure].
///
/// Lỗi DB đến dưới nhiều kiểu (`SqliteException` của sqlite3,
/// `DriftWrappedException`, `CouldNotRollBackException`…) nhưng đều là
/// [Exception]; lỗi lập trình (`Error`: TypeError, StateError…) vẫn ném ra.
Future<Result<T>> guardDatabase<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on Exception catch (e) {
    return Err(StorageFailure('$e'));
  }
}

/// Ghi Keychain / Keystore, đổi [PlatformException] sang [StorageFailure].
Future<Result<T>> guardStorage<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on PlatformException catch (e) {
    return Err(StorageFailure(e.code));
  }
}
