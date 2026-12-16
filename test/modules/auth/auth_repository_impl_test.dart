import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/auth/auth.dart';
import 'package:fleet_companion/modules/auth/data/adapters/token_refresher.dart';
import 'package:fleet_companion/modules/auth/data/models/auth_tokens_dto.dart';
import 'package:fleet_companion/modules/auth/data/models/user_dto.dart';
import 'package:fleet_companion/modules/auth/data/repositories/auth_repository_impl.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/biometric_auth.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/known_accounts.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/token_storage.dart';
import 'package:fleet_companion/modules/auth/data/sources/remote/auth_remote_source.dart';
import 'package:fleet_companion/modules/auth/data/sources/remote/session_remote_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_key_value_store.dart';
import '../../helpers/fake_secure_store.dart';

class _MockApi extends Mock implements AuthRemoteSource;

class _MockBiometric extends Mock implements BiometricAuth;

class _MockRefresher extends Mock implements TokenRefresher;

class _MockSession extends Mock implements SessionRemoteSource;

const _an = AuthUser(id: 'u1', phone: '0901234567', name: 'An');
const _binh = AuthUser(id: 'u2', phone: '0912345678', name: 'Bình');

AuthTokensDto _tokens(AuthUser user, {String suffix = '1'}) => AuthTokensDto(
  accessToken: 'access-$suffix',
  refreshToken: 'refresh-$suffix',
  expiresIn: 300,
  user: UserDto.fromEntity(user),
);

DioException _status(int code) => DioException(
  requestOptions: RequestOptions(path: '/auth/login'),
  response: Response<void>(
    requestOptions: RequestOptions(path: '/auth/login'),
    statusCode: code,
  ),
  type: DioExceptionType.badResponse,
);

void main() {
  late Map<String, String> stored;
  late _MockApi api;
  late _MockBiometric biometric;
  late _MockRefresher refresher;
  late StreamController<void> expired;
  late FakeSecureStore secure;
  late TokenStorage storage;
  late _MockSession session;
  late AuthRepositoryImpl repo;
  late FakeKeyValueStore prefs;

  /// Dữ liệu một phiên đã lưu từ lần mở app trước.
  void seedSession({AuthUser user = _an, bool biometricOn = false}) {
    stored
      ..['auth.access_token'] = 'old-access'
      ..['auth.refresh_token'] = 'old-refresh'
      ..['auth.user'] = jsonEncode(UserDto.fromEntity(user).toJson());
    if (biometricOn) stored['auth.biometric_enabled'] = 'true';
  }

  setUp(() {
    stored = {};
    api = _MockApi();
    biometric = _MockBiometric();
    refresher = _MockRefresher();
    expired = StreamController<void>.broadcast();
    when(() => refresher.sessionExpired).thenAnswer((_) => expired.stream);
    when(() => api.logout(any())).thenAnswer((_) async {});
    when(() => biometric.availableKind())
        .thenAnswer((_) async => BiometricKind.face);
    when(() => biometric.authenticate(any()))
        .thenAnswer((_) async => const Ok(unit));
    secure = FakeSecureStore(stored);
    storage = TokenStorage(secure);
    session = _MockSession();
    when(() => session.me()).thenAnswer((_) async {});
    prefs = FakeKeyValueStore();
    repo = AuthRepositoryImpl(
      api,
      storage,
      biometric,
      refresher,
      session,
      KnownAccounts(prefs),
    );
  });

  tearDown(() async {
    await repo.dispose();
    await expired.close();
  });

  group('restore', () {
    test('chưa có phiên → signedOut', () async {
      await repo.restore();
      expect(repo.session, const AuthSession.signedOut());
    });

    test('có phiên, chưa bật sinh trắc học → vào thẳng app', () async {
      seedSession();
      await repo.restore();
      expect(repo.session, const AuthSession.signedIn(user: _an));
    });

    test('đã bật sinh trắc học → locked', () async {
      seedSession(biometricOn: true);
      await repo.restore();
      expect(
        repo.session,
        const AuthSession.locked(user: _an, kind: BiometricKind.face),
      );
    });

    group('kiểm tra phiên với server', () {
      test('server nhận → vào app', () async {
        seedSession();
        await repo.restore();
        verify(() => session.me()).called(1);
        expect(repo.session, const AuthSession.signedIn(user: _an));
      });

      test('refresh token bị từ chối → signedOut(reason), xoá phiên, không quét sinh trắc học', () async {
        seedSession(biometricOn: true);
        // TokenRefresher thật: bị từ chối → xoá token rồi request lỗi 401.
        when(() => session.me()).thenAnswer((_) async {
          await storage.clear();
          throw _status(401);
        });

        await repo.restore();

        expect(
          repo.session,
          const AuthSession.signedOut(reason: UnauthorizedFailure()),
        );
        expect(stored, isEmpty);
        verifyNever(() => biometric.availableKind());
      });

      test('401 nhưng refresh lỗi mạng (token còn) → vẫn vào app', () async {
        seedSession();
        when(() => session.me()).thenAnswer((_) async => throw _status(401));
        await repo.restore();
        expect(repo.session, const AuthSession.signedIn(user: _an));
      });

      test('mất mạng → vẫn vào app (dùng offline)', () async {
        seedSession();
        when(() => session.me()).thenAnswer(
          (_) async => throw DioException(
            requestOptions: RequestOptions(path: '/me'),
            type: DioExceptionType.connectionError,
          ),
        );
        await repo.restore();
        expect(repo.session, const AuthSession.signedIn(user: _an));
      });

      test('server chậm quá verifyTimeout → vào app, không chờ', () async {
        seedSession();
        final never = Completer<void>();
        when(() => session.me()).thenAnswer((_) => never.future);
        repo.verifyTimeout = const Duration(milliseconds: 10);

        await repo.restore();

        expect(repo.session, const AuthSession.signedIn(user: _an));
      });

      test('chưa có phiên → không gọi server', () async {
        await repo.restore();
        verifyNever(() => session.me());
      });
    });

    test(
      'đã bật nhưng máy không còn sinh trắc học → xoá phiên, đăng nhập lại',
      () async {
        seedSession(biometricOn: true);
        when(() => biometric.availableKind()).thenAnswer((_) async => null);

        await repo.restore();

        expect(repo.session, const AuthSession.signedOut());
        expect(stored, isEmpty);
        verify(() => api.logout('old-refresh')).called(1);
      },
    );
  });

  group('tài khoản đã biết', () {
    test('đăng nhập → nhớ SĐT, tên; đăng xuất vẫn còn', () async {
      when(() => api.login(phone: _an.phone, password: '123456'))
          .thenAnswer((_) async => _tokens(_an));

      await repo.login(phone: _an.phone, password: '123456');
      await repo.logout();

      expect(repo.knownUser('u1'), _an);
      expect(repo.knownUser('u2'), isNull);
    });

    test('đăng nhập tài khoản thứ hai → nhớ cả hai', () async {
      when(() => api.login(phone: _an.phone, password: '1'))
          .thenAnswer((_) async => _tokens(_an));
      when(() => api.login(phone: _binh.phone, password: '2'))
          .thenAnswer((_) async => _tokens(_binh, suffix: '2'));

      await repo.login(phone: _an.phone, password: '1');
      await repo.login(phone: _binh.phone, password: '2');

      expect(repo.knownUser('u1'), _an);
      expect(repo.knownUser('u2'), _binh);
    });

    test('phiên lưu từ trước → mở app ghi bù', () async {
      seedSession();
      await repo.restore();
      expect(repo.knownUser('u1'), _an);
    });

    test('dữ liệu hỏng → coi như chưa biết, không ném lỗi', () {
      prefs.data['auth.known_accounts'] = '{hỏng';
      expect(repo.knownUser('u1'), isNull);
    });
  });

  group('login', () {
    test('đúng → lưu token + user, signedIn, sinh trắc học tắt', () async {
      when(() => api.login(phone: _an.phone, password: '123456'))
          .thenAnswer((_) async => _tokens(_an));

      final r = await repo.login(phone: _an.phone, password: '123456');

      expect(r, const Ok(unit));
      expect(repo.session, const AuthSession.signedIn(user: _an));
      expect(stored['auth.access_token'], 'access-1');
      expect(stored['auth.refresh_token'], 'refresh-1');
      expect(stored.containsKey('auth.biometric_enabled'), isFalse);
    });

    test('sai → Err(Unauthorized), không lưu gì', () async {
      when(
        () => api.login(
          phone: any(named: 'phone'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => throw _status(401));

      final r = await repo.login(phone: _an.phone, password: 'sai');

      expect(r.failureOrNull, isA<UnauthorizedFailure>());
      expect(repo.session, const AuthSession.signedOut());
      expect(stored, isEmpty);
    });

    test('đúng nhưng ghi Keychain lỗi → Err(Storage), không vào app, thu hồi token', () async {
      when(() => api.login(phone: _an.phone, password: '123456'))
          .thenAnswer((_) async => _tokens(_an));
      secure.failWrites = true;

      final r = await repo.login(phone: _an.phone, password: '123456');

      expect(r.failureOrNull, isA<StorageFailure>());
      expect(repo.session, const AuthSession.signedOut());
      expect(stored, isEmpty);
      await pumpEventQueue();
      verify(() => api.logout('refresh-1')).called(1);
    });

    test('đang locked, nhập mật khẩu cùng tài khoản → giữ sinh trắc học, thu hồi token cũ', () async {
      seedSession(biometricOn: true);
      await repo.restore();
      when(() => api.login(phone: _an.phone, password: '123456'))
          .thenAnswer((_) async => _tokens(_an, suffix: '2'));

      await repo.login(phone: _an.phone, password: '123456');
      await Future<void>.delayed(Duration.zero);

      expect(
        repo.session,
        const AuthSession.signedIn(user: _an, biometricEnabled: true),
      );
      expect(stored['auth.biometric_enabled'], 'true');
      verify(() => api.logout('old-refresh')).called(1);
    });

    test(
      'đang locked tài khoản An, đăng nhập Bình → sinh trắc học tắt',
      () async {
        seedSession(biometricOn: true);
        await repo.restore();
        when(() => api.login(phone: _binh.phone, password: '123456'))
            .thenAnswer((_) async => _tokens(_binh));

        await repo.login(phone: _binh.phone, password: '123456');

        expect(repo.session, const AuthSession.signedIn(user: _binh));
        expect(stored.containsKey('auth.biometric_enabled'), isFalse);
      },
    );
  });

  group('sinh trắc học', () {
    test('locked + quét được → signedIn', () async {
      seedSession(biometricOn: true);
      await repo.restore();

      final r = await repo.unlockWithBiometrics(reason: 'r');

      expect(r, const Ok(unit));
      expect(
        repo.session,
        const AuthSession.signedIn(user: _an, biometricEnabled: true),
      );
    });

    test('locked + bị khoá do sai nhiều → vẫn locked, trả lỗi', () async {
      seedSession(biometricOn: true);
      await repo.restore();
      when(() => biometric.authenticate(any())).thenAnswer(
        (_) async =>
            const Err(BiometricFailure(BiometricFailureReason.lockedOut)),
      );

      final r = await repo.unlockWithBiometrics(reason: 'r');

      expect(r.failureOrNull, isA<BiometricFailure>());
      expect(repo.session, isA<AuthLocked>());
    });

    test('bật: phải quét thành công mới lưu cờ', () async {
      seedSession();
      await repo.restore();
      when(() => biometric.authenticate(any()))
          .thenAnswer((_) async => const Err(CancelledFailure()));

      await repo.enableBiometrics(reason: 'r');
      expect(stored.containsKey('auth.biometric_enabled'), isFalse);

      when(() => biometric.authenticate(any()))
          .thenAnswer((_) async => const Ok(unit));
      await repo.enableBiometrics(reason: 'r');

      expect(stored['auth.biometric_enabled'], 'true');
      expect(
        repo.session,
        const AuthSession.signedIn(user: _an, biometricEnabled: true),
      );
    });

    test('bật trên máy không hỗ trợ → BiometricFailure(unavailable)', () async {
      seedSession();
      await repo.restore();
      when(() => biometric.availableKind()).thenAnswer((_) async => null);

      final r = await repo.enableBiometrics(reason: 'r');

      expect(
        r.failureOrNull,
        isA<BiometricFailure>().having(
          (f) => f.reason,
          'reason',
          BiometricFailureReason.unavailable,
        ),
      );
      verifyNever(() => biometric.authenticate(any()));
    });
  });

  test(
    'logout: xoá hết (kể cả cờ sinh trắc học), báo server thu hồi',
    () async {
      seedSession(biometricOn: true);
      await repo.restore();

      await repo.logout();
      await Future<void>.delayed(Duration.zero);

      expect(repo.session, const AuthSession.signedOut());
      expect(stored, isEmpty);
      verify(() => api.logout('old-refresh')).called(1);
    },
  );

  test('logout khi mất mạng vẫn đăng xuất được', () async {
    seedSession();
    await repo.restore();
    when(() => api.logout(any())).thenAnswer(
      (_) async => throw DioException(
        requestOptions: RequestOptions(path: '/auth/logout'),
        type: DioExceptionType.connectionError,
      ),
    );

    await repo.logout();
    await Future<void>.delayed(Duration.zero);

    expect(repo.session, const AuthSession.signedOut());
    expect(stored, isEmpty);
  });

  test('refresh token bị từ chối → signedOut(reason: Unauthorized)', () async {
    seedSession();
    await repo.restore();

    expired.add(null);
    await Future<void>.delayed(Duration.zero);

    expect(
      repo.session,
      const AuthSession.signedOut(reason: UnauthorizedFailure()),
    );
    expect(stored, isEmpty);
  });

  test('watchSession phát phiên hiện tại ngay khi nghe', () async {
    seedSession();
    await repo.restore();

    expect(
      await repo.watchSession().first,
      const AuthSession.signedIn(user: _an),
    );
  });
}
