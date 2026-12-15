import 'package:fleet_companion/shared/session/contracts/current_user.dart';

/// [CurrentUser] đổi được trong test (đăng nhập / đăng xuất / đổi tài khoản).
class FakeCurrentUser implements CurrentUser {
  FakeCurrentUser([this.id = 'u1']);

  @override
  String? id;
}
