import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/auth/data/sources/local/token_storage.dart';
import 'package:fleet_companion/modules/auth/data/sources/remote/auth_remote_source.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:injectable/injectable.dart';

/// Lấy access token mới bằng refresh token – **một lần cho nhiều request**.
///
/// nhiều request cùng nhận 401 → chỉ 1 lời gọi `/auth/refresh`, các cái còn lại chờ
/// chung kết quả. Gọi nhiều lần thì server (xoay vòng refresh token) sẽ coi lần
/// sau là dùng lại token cũ và huỷ cả phiên.
@lazySingleton
class TokenRefresher {
  TokenRefresher(this._remote, this._storage);

  final AuthRemoteSource _remote;
  final TokenStorage _storage;

  Future<String?>? _inFlight;
  final _expired = StreamController<void>.broadcast();

  /// Refresh token bị từ chối (hết hạn / thu hồi) → phải đăng nhập lại.
  Stream<void> get sessionExpired => _expired.stream;

  /// Trả access token mới, hoặc `null` nếu không lấy được.
  /// [failedAccessToken]: token của request vừa bị 401 – nếu token hiện tại đã
  /// khác (request khác vừa refresh xong) thì dùng luôn, không refresh nữa.
  Future<String?> refresh({String? failedAccessToken}) {
    final current = _storage.accessToken;
    if (current != null && current != failedAccessToken) {
      return Future.value(current);
    }
    return _inFlight ??= _refresh().whenComplete(() => _inFlight = null);
  }

  Future<String?> _refresh() async {
    final refreshToken = _storage.refreshToken;
    if (refreshToken == null) return null;

    final result = await guardApi(() => _remote.refresh(refreshToken));
    switch (result) {
      case Ok(:final value):
        await _storage.saveTokens(
          access: value.accessToken,
          refresh: value.refreshToken,
        );
        return value.accessToken;
      case Err(failure: UnauthorizedFailure()):
        // Token bị từ chối không dùng lại được → xoá ngay, trước khi báo: ai
        // đang chờ request (vd kiểm tra phiên ở splash) thấy phiên đã mất.
        await _storage.clear();
        _expired.add(null);
        return null;
      case Err():
        // Mất mạng / server lỗi: giữ phiên, request lỗi như bình thường.
        return null;
    }
  }

  @disposeMethod
  Future<void> dispose() => _expired.close();
}
