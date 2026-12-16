import 'package:fleet_companion/modules/auth/data/adapters/token_refresher.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/token_storage.dart';
import 'package:fleet_companion/shared/network/contracts/token_provider.dart';
import 'package:injectable/injectable.dart';

/// Cài đặt [TokenProvider] (dùng bởi `AuthInterceptor` ở `shared/network`).
@LazySingleton(as: TokenProvider)
class AuthTokenProvider implements TokenProvider {
  AuthTokenProvider(this._storage, this._refresher);

  final TokenStorage _storage;
  final TokenRefresher _refresher;

  @override
  String? get accessToken => _storage.accessToken;

  @override
  Future<String?> refreshAccessToken({String? failedAccessToken}) =>
      _refresher.refresh(failedAccessToken: failedAccessToken);
}
