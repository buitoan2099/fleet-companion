import 'package:fleet_companion/core/result/failure.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:flutter/widgets.dart';

/// Dịch [Failure] sang câu cho người dùng theo ngôn ngữ hiện tại.
/// Chỉ dùng ở UI (`features/`).
///
/// ```dart
/// AppToast.show(context, title: failure.message(context), tone: Tone.error);
/// ```
extension FailureMessage on Failure {
  String message(BuildContext context) {
    final lang = context.lang;
    return switch (this) {
      NotConnectedFailure() => lang.vehicleNotConnected,
      NotSupportedFailure() => lang.vehicleConnectFailed,
      PermissionFailure() => lang.errorPermissionDenied,
      LocationServiceOffFailure() => lang.errorLocationServiceOff,
      TripActiveFailure() => lang.errorTripActive,
      BluetoothOffFailure() => lang.errorBluetoothOff,
      DeviceIncompatibleFailure() => lang.errorDeviceIncompatible,
      VehicleNotRespondingFailure() => lang.errorVehicleNotResponding,
      NoInternetFailure() => lang.errorNetwork,
      TimeoutFailure() => lang.errorTimeout,
      UnauthorizedFailure() => lang.errorUnauthorized,
      ServerFailure(:final statusCode) => lang.errorServer(statusCode),
      BiometricFailure(:final reason) => switch (reason) {
        BiometricFailureReason.unavailable => lang.authBiometricUnavailable,
        BiometricFailureReason.notEnrolled => lang.authBiometricNotEnrolled,
        BiometricFailureReason.lockedOut => lang.authBiometricLockedOut,
      },
      // Liệt kê đủ để sealed kiểm tra; thêm loại Failure mới → chỗ này báo lỗi biên dịch.
      NativeFailure() ||
      RequestFailure() ||
      CancelledFailure() ||
      StorageFailure() ||
      UnknownFailure() => lang.errorGeneric,
    };
  }
}
