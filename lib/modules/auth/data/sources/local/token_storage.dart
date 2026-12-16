import 'dart:convert';

import 'package:fleet_companion/modules/auth/data/models/user_dto.dart';
import 'package:fleet_companion/modules/auth/domain/entities/auth_user.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:fleet_companion/shared/storage/secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Token + người dùng + cờ sinh trắc học, lưu trong Keychain / Keystore.
///
/// Cờ sinh trắc học cũng để ở đây (không để SharedPreferences): sửa được cờ
/// là bỏ qua được bước quét.
///
/// Token được giữ thêm trong bộ nhớ để mỗi request không phải đọc Keychain.
@lazySingleton
class TokenStorage {
  TokenStorage(this._storage);

  final SecureStore _storage;

  static const _accessKey = 'auth.access_token';
  static const _refreshKey = 'auth.refresh_token';
  static const _userKey = 'auth.user';
  static const _biometricKey = 'auth.biometric_enabled';

  String? _access;
  String? _refresh;

  String? get accessToken => _access;
  String? get refreshToken => _refresh;

  /// Đọc token vào bộ nhớ. Gọi khi mở app.
  Future<void> load() async {
    _access = await _storage.read(_accessKey);
    _refresh = await _storage.read(_refreshKey);
  }

  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    _access = access;
    _refresh = refresh;
    await _storage.write(_accessKey, access);
    await _storage.write(_refreshKey, refresh);
  }

  Future<AuthUser?> readUser() async {
    final raw = await _storage.read(_userKey);
    if (raw == null) return null;
    try {
      return UserDto.fromJson(jsonDecode(raw) as Map<String, dynamic>)
          .toEntity();
    } on Object {
      return null; // dữ liệu hỏng / phiên bản cũ → coi như chưa đăng nhập
    }
  }

  Future<void> saveUser(AuthUser user) =>
      _storage.write(_userKey, jsonEncode(UserDto.fromEntity(user).toJson()));

  Future<bool> readBiometricEnabled() async =>
      await _storage.read(_biometricKey) == 'true';

  Future<void> setBiometricEnabled({required bool enabled}) => enabled
      ? _storage.write(_biometricKey, 'true')
      : _storage.delete(_biometricKey);

  /// Xoá toàn bộ phiên (đăng xuất / phiên hết hạn). Chỉ xoá key `auth.*`,
  /// không đụng bí mật của module khác. Lỗi xoá một key không chặn key sau.
  Future<void> clear() async {
    _access = null;
    _refresh = null;
    for (final key in [_accessKey, _refreshKey, _userKey, _biometricKey]) {
      await guardStorage(() => _storage.delete(key));
    }
  }
}
