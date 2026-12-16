import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/auth/domain/entities/biometric_kind.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';

/// Bọc `local_auth`: hỏi máy có sinh trắc học không, và hiện hộp thoại quét.
@lazySingleton
class BiometricAuth {
  BiometricAuth(this._auth);

  final LocalAuthentication _auth;

  /// `null` khi máy không hỗ trợ / chưa cài / plugin lỗi – chỉ dùng để quyết
  /// định hiện hay ẩn tính năng, không cần biết lý do.
  Future<BiometricKind?> availableKind() async {
    final result = await guardBiometric(() async {
      if (!await _auth.isDeviceSupported() || !await _auth.canCheckBiometrics) {
        return null;
      }
      final types = await _auth.getAvailableBiometrics();
      if (types.isEmpty) return null;
      // Android thường chỉ báo strong / weak, không nói rõ loại → gọi là "vân tay".
      return types.contains(BiometricType.face)
          ? BiometricKind.face
          : BiometricKind.fingerprint;
    });
    return result.valueOrNull;
  }

  /// Chỉ sinh trắc học (không cho dùng mã khoá máy thay): mật khẩu app mới là
  /// phương án dự phòng.
  Future<Result<Unit>> authenticate(String reason) async {
    final result = await guardBiometric(
      () => _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      ),
    );
    return switch (result) {
      Ok(value: true) => const Ok(unit),
      // Quét không khớp mà không có lỗi gì thêm → coi như chưa xác thực.
      Ok() => const Err(CancelledFailure()),
      Err(:final failure) => Err(failure),
    };
  }
}
