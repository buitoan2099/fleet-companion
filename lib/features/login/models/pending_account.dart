import 'package:fleet_companion/modules/auth/auth.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'pending_account.freezed.dart';

/// Một tài khoản khác còn dữ liệu chưa gửi trên máy – hiện ở hộp thoại màn
/// đăng nhập. [user] `null` khi máy không còn biết SĐT / tên của tài khoản.
@freezed
abstract class PendingAccount with _$PendingAccount {
  const factory PendingAccount({
    required PendingOwner pending,
    AuthUser? user,
  }) = _PendingAccount;
}
