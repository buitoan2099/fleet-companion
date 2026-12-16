import 'package:fleet_companion/modules/auth/domain/entities/auth_session.dart';
import 'package:fleet_companion/modules/auth/domain/repositories/auth_repository.dart';
import 'package:fleet_companion/shared/session/contracts/current_user.dart';
import 'package:injectable/injectable.dart';

/// Cài đặt [CurrentUser] từ phiên của [AuthRepository].
@LazySingleton(as: CurrentUser)
class AuthCurrentUser implements CurrentUser {
  AuthCurrentUser(this._auth);

  final AuthRepository _auth;

  @override
  String? get id => switch (_auth.session) {
    AuthSignedIn(:final user) => user.id,
    AuthLocked(:final user) => user.id,
    AuthSignedOut() => null,
  };
}
