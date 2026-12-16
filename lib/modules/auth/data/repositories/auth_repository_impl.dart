import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/auth/data/adapters/token_refresher.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/biometric_auth.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/known_accounts.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/token_storage.dart';
import 'package:fleet_companion/modules/auth/data/sources/remote/auth_remote_source.dart';
import 'package:fleet_companion/modules/auth/data/sources/remote/session_remote_source.dart';
import 'package:fleet_companion/modules/auth/domain/entities/auth_session.dart';
import 'package:fleet_companion/modules/auth/domain/entities/auth_user.dart';
import 'package:fleet_companion/modules/auth/domain/entities/biometric_kind.dart';
import 'package:fleet_companion/modules/auth/domain/repositories/auth_repository.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';

/// Giữ phiên đăng nhập cho cả app.
///
/// Mở app (splash, [restore]): còn phiên trên máy → hỏi server `GET /me` để
/// biết phiên còn dùng được. Server từ chối → về màn đăng nhập. Mất mạng /
/// server lỗi / quá [verifyTimeout] → vẫn vào (tài xế phải dùng được offline).
///
/// Quy tắc sinh trắc học:
/// - Chỉ bật được khi đã đăng nhập, và phải quét thành công.
/// - Đã bật → mỗi lần mở app phiên ở trạng thái `locked`, quét mới vào.
/// - Đăng xuất (hoặc phiên hết hạn) → tắt; đăng nhập lại phải bật lại.
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._authRemote,
    this._storage,
    this._biometric,
    this._refresher,
    this._sessionRemote,
    this._known,
  ) {
    _expiredSub = _refresher.sessionExpired.listen((_) => unawaited(_expire()));
  }

  final AuthRemoteSource _authRemote;
  final TokenStorage _storage;
  final BiometricAuth _biometric;
  final TokenRefresher _refresher;
  final SessionRemoteSource _sessionRemote;
  final KnownAccounts _known;

  /// Chờ server tối đa chừng này ở splash. Server ngủ (Render free dậy mất
  /// 30–60 s) / mạng chậm → vào app luôn; request vẫn chạy tiếp, phiên bị từ
  /// chối thì `sessionExpired` đưa về màn đăng nhập sau.
  @visibleForTesting
  Duration verifyTimeout = const Duration(seconds: 5);
  late final StreamSubscription<void> _expiredSub;
  final _changes = StreamController<AuthSession>.broadcast();

  AuthSession _state = const AuthSession.signedOut();

  @override
  AuthSession get session => _state;

  @override
  Stream<AuthSession> watchSession() => Stream.multi((controller) {
    controller.add(_state);
    final sub = _changes.stream.listen(
      controller.add,
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.onCancel = sub.cancel;
  });

  @override
  Future<Result<Unit>> restore() => guardStorage(() async {
    await _storage.load();
    final user = await _storage.readUser();
    if (_storage.refreshToken == null || user == null) {
      _emit(const AuthSession.signedOut());
      return unit;
    }
    // Phiên lưu từ trước khi có danh sách này → ghi bù.
    await _known.remember(user);
    if (!await _sessionAlive()) {
      // TokenRefresher đã xoá token; xoá nốt user + cờ sinh trắc học.
      await _expire();
      return unit;
    }
    if (!await _storage.readBiometricEnabled()) {
      // Không bật sinh trắc học → vào thẳng app (như app thật: không bắt đăng
      // nhập lại mỗi lần mở). Access token hết hạn thì interceptor tự refresh.
      _emit(AuthSession.signedIn(user: user));
      return unit;
    }
    final kind = await _biometric.availableKind();
    if (kind == null) {
      // Đã bật nhưng máy không còn sinh trắc học (xoá vân tay, tắt Face ID)
      // → không mở khoá được → bắt đăng nhập lại bằng mật khẩu.
      await logout();
      return unit;
    }
    _emit(AuthSession.locked(user: user, kind: kind));
    return unit;
  });

  @override
  Future<Result<Unit>> login({
    required String phone,
    required String password,
  }) async {
    final previous = _state;
    final oldRefresh = _storage.refreshToken;
    final result = await guardApi(
      () => _authRemote.login(phone: phone, password: password),
    );
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final tokens):
        final user = tokens.user.toEntity();
        // Đang khoá bằng sinh trắc học mà nhập mật khẩu của chính tài khoản đó
        // → giữ cờ. Tài khoản khác → không có cờ.
        final keepBiometric =
            previous is AuthLocked && previous.user.phone == user.phone;
        final saved = await guardStorage(() async {
          await _storage.saveTokens(
            access: tokens.accessToken,
            refresh: tokens.refreshToken,
          );
          await _storage.saveUser(user);
          await _storage.setBiometricEnabled(enabled: keepBiometric);
        });
        if (saved case Err(:final failure)) {
          // Lưu dở → dọn để lần mở sau không vào bằng phiên nửa vời.
          await _storage.clear();
          unawaited(_revoke(tokens.refreshToken));
          return Err(failure);
        }
        if (oldRefresh != null) unawaited(_revoke(oldRefresh));
        await _known.remember(user);
        _emit(
          AuthSession.signedIn(user: user, biometricEnabled: keepBiometric),
        );
        return const Ok(unit);
    }
  }

  @override
  Future<Result<Unit>> unlockWithBiometrics({required String reason}) async {
    final locked = _state;
    if (locked is! AuthLocked) return const Err(CancelledFailure());
    final result = await _biometric.authenticate(reason);
    // Có thể đã đăng xuất / đăng nhập bằng mật khẩu trong lúc hộp thoại mở.
    if (result is Ok<Unit> && _state == locked) {
      _emit(AuthSession.signedIn(user: locked.user, biometricEnabled: true));
    }
    return result;
  }

  @override
  AuthUser? knownUser(String id) => _known.find(id);

  @override
  Future<BiometricKind?> availableBiometric() => _biometric.availableKind();

  @override
  Future<Result<Unit>> enableBiometrics({required String reason}) async {
    if (_state is! AuthSignedIn) return const Err(CancelledFailure());
    if (await _biometric.availableKind() == null) {
      return const Err(BiometricFailure(BiometricFailureReason.unavailable));
    }
    final result = await _biometric.authenticate(reason);
    final current = _state;
    if (result is Ok<Unit> && current is AuthSignedIn) {
      await _storage.setBiometricEnabled(enabled: true);
      _emit(current.copyWith(biometricEnabled: true));
    }
    return result;
  }

  @override
  Future<void> disableBiometrics() async {
    await _storage.setBiometricEnabled(enabled: false);
    final current = _state;
    if (current is AuthSignedIn) {
      _emit(current.copyWith(biometricEnabled: false));
    }
  }

  @override
  Future<void> logout() async {
    final refresh = _storage.refreshToken;
    // Xoá trên máy trước → đăng xuất được cả khi mất mạng; báo server sau.
    await _storage.clear();
    _emit(const AuthSession.signedOut());
    if (refresh != null) unawaited(_revoke(refresh));
  }

  /// `false` chỉ khi server từ chối refresh token (TokenRefresher đã xoá
  /// token). Mọi lỗi khác (mất mạng, 5xx, refresh lỗi mạng, quá giờ) → `true`:
  /// không đăng xuất vì lỗi mạng.
  Future<bool> _sessionAlive() async {
    try {
      await guardApi(_sessionRemote.me).timeout(verifyTimeout);
    } on TimeoutException {
      return true;
    }
    return _storage.refreshToken != null;
  }

  Future<void> _expire() async {
    await _storage.clear();
    _emit(const AuthSession.signedOut(reason: UnauthorizedFailure()));
  }

  /// Báo server thu hồi refresh token. Lỗi mạng bỏ qua: token tự hết hạn.
  Future<void> _revoke(String refreshToken) async {
    await guardApi(() => _authRemote.logout(refreshToken));
  }

  void _emit(AuthSession next) {
    if (next == _state) return;
    _state = next;
    _changes.add(next);
  }

  /// Singleton sống cả app; test gọi để dọn. Không dùng `@disposeMethod` vì
  /// đăng ký `as: AuthRepository` (interface không có `dispose`).
  Future<void> dispose() async {
    await _expiredSub.cancel();
    await _changes.close();
  }
}
