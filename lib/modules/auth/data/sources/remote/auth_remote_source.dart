import 'package:dio/dio.dart';
import 'package:fleet_companion/modules/auth/data/models/auth_tokens_dto.dart';
import 'package:fleet_companion/shared/network/clients/dio_client.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AuthRemoteSource {
  AuthRemoteSource(@Named(DioClient.bareName) this._dio);

  final Dio _dio;

  Future<AuthTokensDto> login({
    required String phone,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'phone': phone, 'password': password},
    );
    return AuthTokensDto.fromJson(res.data!);
  }

  Future<AuthTokensDto> refresh(String refreshToken) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    return AuthTokensDto.fromJson(res.data!);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post<void>('/auth/logout', data: {'refreshToken': refreshToken});
  }
}
