import 'dart:convert';
import 'dart:math';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

/// Tài khoản giả + phiên đăng nhập trong bộ nhớ (mất khi tắt server).
///
/// - Access token sống ngắn ([accessTtl]), refresh token sống dài ([refreshTtl]).
/// - Refresh **xoay vòng**: mỗi lần refresh cấp cặp mới, refresh token cũ hết
///   hiệu lực. Dùng lại refresh token cũ → 401 và huỷ cả phiên (nghi bị lộ).
class AuthApi {
  AuthApi({
    this.accessTtl = const Duration(minutes: 10),
    this.refreshTtl = const Duration(days: 30),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration accessTtl;
  final Duration refreshTtl;
  final DateTime Function() _now;

  static const _users = {
    '0901234567': (id: 'u1', name: 'Nguyễn Văn An', password: '123456'),
    '0912345678': (id: 'u2', name: 'Trần Thị Bình', password: '123456'),
    '0913216520': (id: 'u3', name: 'Văn Toàn', password: '123456'),
  };

  final _random = Random.secure();
  final _access = <String, ({String phone, DateTime expiresAt})>{};
  final _refresh =
      <String, ({String phone, String family, DateTime expiresAt})>{};

  /// Refresh token đã dùng → family của nó (để phát hiện dùng lại).
  final _usedRefresh = <String, String>{};

  Router get router => Router()
    ..post('/auth/login', _login)
    ..post('/auth/refresh', _refreshTokens)
    ..post('/auth/logout', _logout)
    ..get('/me', _me);

  /// Middleware cho route cần đăng nhập: thiếu / hết hạn access token → 401.
  String? phoneOf(Request request) {
    final header = request.headers['authorization'];
    if (header == null || !header.startsWith('Bearer ')) return null;
    final session = _access[header.substring(7)];
    if (session == null || _now().isAfter(session.expiresAt)) return null;
    return session.phone;
  }

  Future<Response> _login(Request request) async {
    final body = await _json(request);
    final phone = body['phone'];
    final user = _users[phone];
    if (phone is! String || user == null || user.password != body['password']) {
      return _error(401, 'invalid_credentials');
    }
    return _ok(_issue(phone, family: _token()));
  }

  Future<Response> _refreshTokens(Request request) async {
    final token = (await _json(request))['refreshToken'];
    if (token is! String) return _error(400, 'missing_refresh_token');

    final reusedFamily = _usedRefresh[token];
    if (reusedFamily != null) {
      _revokeFamily(reusedFamily);
      return _error(401, 'refresh_token_reused');
    }
    final session = _refresh.remove(token);
    if (session == null || _now().isAfter(session.expiresAt)) {
      return _error(401, 'invalid_refresh_token');
    }
    _usedRefresh[token] = session.family;
    return _ok(_issue(session.phone, family: session.family));
  }

  Future<Response> _logout(Request request) async {
    final token = (await _json(request))['refreshToken'];
    final session = token is String ? _refresh[token] : null;
    if (session != null) _revokeFamily(session.family);
    return Response(204);
  }

  Response _me(Request request) {
    final phone = phoneOf(request);
    if (phone == null) return _error(401, 'unauthorized');
    return _ok({'user': _userJson(phone)});
  }

  Map<String, Object?> _issue(String phone, {required String family}) {
    final access = _token();
    final refresh = _token();
    final now = _now();
    _access[access] = (phone: phone, expiresAt: now.add(accessTtl));
    _refresh[refresh] = (
      phone: phone,
      family: family,
      expiresAt: now.add(refreshTtl),
    );
    return {
      'accessToken': access,
      'refreshToken': refresh,
      'expiresIn': accessTtl.inSeconds,
      'user': _userJson(phone),
    };
  }

  void _revokeFamily(String family) {
    _refresh.removeWhere((_, s) => s.family == family);
  }

  Map<String, Object?> _userJson(String phone) {
    final user = _users[phone]!;
    return {'id': user.id, 'phone': phone, 'name': user.name};
  }

  String _token() => base64Url
      .encode(List<int>.generate(32, (_) => _random.nextInt(256)))
      .replaceAll('=', '');

  static Future<Map<String, Object?>> _json(Request request) async {
    try {
      final decoded = jsonDecode(await request.readAsString());
      return decoded is Map<String, Object?> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  static Response _ok(Map<String, Object?> body) => Response.ok(
    jsonEncode(body),
    headers: {'content-type': 'application/json'},
  );

  static Response _error(int status, String code) => Response(
    status,
    body: jsonEncode({'error': code}),
    headers: {'content-type': 'application/json'},
  );
}
