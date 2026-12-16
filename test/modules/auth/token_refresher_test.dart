import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fleet_companion/modules/auth/data/adapters/token_refresher.dart';
import 'package:fleet_companion/modules/auth/data/models/auth_tokens_dto.dart';
import 'package:fleet_companion/modules/auth/data/models/user_dto.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/token_storage.dart';
import 'package:fleet_companion/modules/auth/data/sources/remote/auth_remote_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_secure_store.dart';

class _MockApi extends Mock implements AuthRemoteSource;

const _newTokens = AuthTokensDto(
  accessToken: 'access-2',
  refreshToken: 'refresh-2',
  expiresIn: 300,
  user: UserDto(id: 'u1', phone: '0901234567', name: 'An'),
);

DioException _error({int? status}) => DioException(
  requestOptions: RequestOptions(path: '/auth/refresh'),
  response: status == null
      ? null
      : Response<void>(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          statusCode: status,
        ),
  type: status == null
      ? DioExceptionType.connectionError
      : DioExceptionType.badResponse,
);

void main() {
  late _MockApi api;
  late TokenStorage storage;
  late TokenRefresher refresher;

  setUp(() async {
    api = _MockApi();
    storage = TokenStorage(
      FakeSecureStore({
        'auth.access_token': 'access-1',
        'auth.refresh_token': 'refresh-1',
      }),
    );
    await storage.load();
    refresher = TokenRefresher(api, storage);
  });

  tearDown(() => refresher.dispose());

  test('nhiều request cùng 401 → chỉ gọi /auth/refresh một lần', () async {
    final gate = Completer<AuthTokensDto>();
    when(() => api.refresh('refresh-1')).thenAnswer((_) => gate.future);

    final results = [
      refresher.refresh(failedAccessToken: 'access-1'),
      refresher.refresh(failedAccessToken: 'access-1'),
      refresher.refresh(failedAccessToken: 'access-1'),
    ];
    gate.complete(_newTokens);

    expect(await Future.wait(results), ['access-2', 'access-2', 'access-2']);
    verify(() => api.refresh(any())).called(1);
    expect(storage.refreshToken, 'refresh-2');
  });

  test(
    'token hiện tại đã khác token bị 401 → dùng luôn, không refresh',
    () async {
      expect(
        await refresher.refresh(failedAccessToken: 'access-0'),
        'access-1',
      );
      verifyNever(() => api.refresh(any()));
    },
  );

  test(
    'refresh token bị từ chối (401) → xoá token, báo sessionExpired, trả null',
    () async {
      when(() => api.refresh(any()))
          .thenAnswer((_) async => throw _error(status: 401));
      final expired = expectLater(refresher.sessionExpired, emits(null));

      expect(await refresher.refresh(failedAccessToken: 'access-1'), isNull);
      await expired;
      // Xoá ngay, không đợi AuthRepository → ai đang chờ thấy phiên đã mất.
      expect(storage.refreshToken, isNull);
      expect(storage.accessToken, isNull);
    },
  );

  test('mất mạng khi refresh → trả null nhưng KHÔNG đăng xuất', () async {
    when(() => api.refresh(any())).thenAnswer((_) async => throw _error());
    var expired = false;
    final sub = refresher.sessionExpired.listen((_) => expired = true);

    expect(await refresher.refresh(failedAccessToken: 'access-1'), isNull);
    await Future<void>.delayed(Duration.zero);

    expect(expired, isFalse);
    expect(storage.refreshToken, 'refresh-1');
    await sub.cancel();
  });

  test(
    'refresh xong, lần 401 sau lại refresh được (không kẹt Future cũ)',
    () async {
      when(() => api.refresh(any())).thenAnswer((_) async => _newTokens);
      await refresher.refresh(failedAccessToken: 'access-1');

      await refresher.refresh(failedAccessToken: 'access-2');

      verify(() => api.refresh(any())).called(2);
    },
  );
}
