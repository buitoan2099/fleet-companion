import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/auth/domain/entities/auth_session.dart';
import 'package:fleet_companion/modules/auth/domain/entities/auth_user.dart';
import 'package:fleet_companion/modules/auth/domain/entities/biometric_kind.dart';

/// Đăng nhập, giữ phiên, sinh trắc học. Lỗi trả về [Err], không ném exception.
abstract interface class AuthRepository {
  /// Phiên hiện tại (đọc đồng bộ – router dùng trong `redirect`).
  AuthSession get session;

  /// Phát ngay phiên hiện tại khi bắt đầu nghe, sau đó mọi thay đổi.
  Stream<AuthSession> watchSession();

  /// Đọc phiên đã lưu khi mở app (màn splash). Gọi lại được: lỗi đọc
  /// Keychain / Keystore → `Err(StorageFailure)`, thử lại sau.
  Future<Result<Unit>> restore();

  /// Sai SĐT / mật khẩu → `Err(UnauthorizedFailure())`.
  Future<Result<Unit>> login({required String phone, required String password});

  /// Chỉ dùng khi [session] là `locked`. Người dùng huỷ → `Err(CancelledFailure())`.
  /// [reason] là câu hiện trên hộp thoại của hệ điều hành (đã dịch).
  Future<Result<Unit>> unlockWithBiometrics({required String reason});

  /// Tài khoản từng đăng nhập trên máy có [id] (SĐT, tên), `null` nếu không
  /// biết – dùng khi hỏi về dữ liệu chưa gửi của tài khoản khác.
  AuthUser? knownUser(String id);

  /// Loại sinh trắc học máy dùng được, `null` nếu không có.
  Future<BiometricKind?> availableBiometric();

  /// Bật đăng nhập bằng sinh trắc học: phải quét thành công mới bật.
  Future<Result<Unit>> enableBiometrics({required String reason});

  Future<void> disableBiometrics();

  /// Xoá phiên trên máy (kể cả cờ sinh trắc học), báo server thu hồi token.
  /// Chạy được cả khi mất mạng.
  Future<void> logout();
}
