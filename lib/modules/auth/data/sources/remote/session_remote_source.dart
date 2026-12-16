import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// API cần access token (Dio có `AuthInterceptor`: 401 → refresh → gửi lại).
///
/// Tách khỏi `AuthRemoteSource` (Dio trần): Dio có interceptor phụ thuộc
/// `TokenRefresher` → `AuthRemoteSource`; để chung một lớp sẽ thành vòng phụ thuộc.
@lazySingleton
class SessionRemoteSource {
  SessionRemoteSource(this._dio);

  final Dio _dio;

  /// `GET /me` – chỉ để biết phiên còn dùng được.
  Future<void> me() async {
    await _dio.get<Map<String, dynamic>>('/me');
  }
}
