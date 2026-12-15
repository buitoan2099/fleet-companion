import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/core/validation/phone_validator.dart';
import 'package:fleet_companion/features/login/models/pending_account.dart';
import 'package:fleet_companion/modules/auth/auth.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_state.freezed.dart';

@freezed
abstract class LoginState with _$LoginState {
  const factory LoginState({
    @Default('') String phone,
    @Default('') String password,

    /// Chỉ hiện lỗi SĐT sau khi bấm Đăng nhập (không báo lỗi khi đang gõ).
    @Default(false) bool showPhoneError,
    @Default(false) bool submitting,

    /// Phiên đang khoá bằng sinh trắc học: hiện lời chào + nút Face ID / vân tay.
    AuthUser? lockedUser,
    BiometricKind? biometricKind,

    /// Tài khoản khác còn dữ liệu chưa gửi (nhiều mục nhất trước) → hộp thoại
    /// hỏi đăng nhập để gửi tiếp hay huỷ. Rỗng = không hỏi.
    @Default(<PendingAccount>[]) List<PendingAccount> pendingAccounts,

    /// Đổi mỗi lần điền sẵn SĐT từ hộp thoại → ô SĐT dựng lại với giá trị mới
    /// (ô dùng `initialValue`).
    @Default(0) int phonePrefill,

    /// Vừa xoá xong dữ liệu chưa gửi → báo một lần.
    @Default(false) bool discarded,

    /// Lỗi lần gửi gần nhất → snackbar. Xoá về null khi bắt đầu gửi lần mới,
    /// để cùng một lỗi lặp lại vẫn hiện snackbar.
    Failure? failure,
  }) = _LoginState;

  const LoginState._();

  bool get canSubmit => phone.isNotEmpty && password.isNotEmpty && !submitting;

  bool get phoneInvalid => showPhoneError && !PhoneValidator.isValid(phone);
}
