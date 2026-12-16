import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fleet_companion/modules/evidence/data/sources/remote/uploads_remote_source.dart';
import 'package:fleet_companion/shared/network/contracts/token_provider.dart';
import 'package:fleet_companion/shared/network/interceptors/auth_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokens extends Mock implements TokenProvider;

/// Server giả cho PATCH: đọc hết body (như server thật), chỉ nhận
/// `Bearer valid`; nhận thì trả `Upload-Offset` = offset + số byte đã đọc.
class _UploadAdapter implements HttpClientAdapter {
  final requests = <({String? auth, String? type, int length})>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final length =
        await requestStream?.fold<int>(0, (sum, c) => sum + c.length) ?? 0;
    final auth = options.headers['Authorization'] as String?;
    requests.add((
      auth: auth,
      type: options.headers[Headers.contentTypeHeader] as String?,
      length: length,
    ));
    if (auth != 'Bearer valid') return ResponseBody.fromString('', 401);
    final offset = int.parse('${options.headers['Upload-Offset']}');
    return ResponseBody.fromString(
      '',
      204,
      headers: {
        'upload-offset': ['${offset + length}'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _MockTokens tokens;
  late _UploadAdapter adapter;
  late UploadsRemoteSource client;

  setUp(() {
    tokens = _MockTokens();
    adapter = _UploadAdapter();
    final retryDio = Dio()..httpClientAdapter = adapter;
    final dio = Dio()
      ..httpClientAdapter = adapter
      ..interceptors.add(AuthInterceptor(tokens, retryDio));
    client = UploadsRemoteSource(dio);
  });

  test('patch gửi nguyên byte của chunk (không mã hoá JSON)', () async {
    when(() => tokens.accessToken).thenReturn('valid');

    final offset = await client.patch('u1', 100, Uint8List(1024));

    expect(offset, 1124);
    expect(adapter.requests.single.length, 1024);
    expect(adapter.requests.single.type, 'application/offset+octet-stream');
  });

  test('token hết hạn giữa lúc tải → refresh, gửi lại đủ chunk', () async {
    when(() => tokens.accessToken).thenReturn('expired');
    when(() => tokens.refreshAccessToken(failedAccessToken: 'expired'))
        .thenAnswer((_) async => 'valid');

    final offset = await client.patch('u1', 0, Uint8List(1024));

    expect(offset, 1024);
    expect(adapter.requests.map((r) => r.auth), [
      'Bearer expired',
      'Bearer valid',
    ]);
    // Lần gửi lại có đủ body: body Stream chỉ đọc được một lần sẽ lỗi ở đây.
    expect(adapter.requests.map((r) => r.length), [1024, 1024]);
  });
}
