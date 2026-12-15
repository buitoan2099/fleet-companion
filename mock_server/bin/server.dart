import 'dart:io';

import 'package:mock_server/auth_api.dart';
import 'package:mock_server/faults.dart';
import 'package:mock_server/trips_api.dart';
import 'package:mock_server/uploads_api.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';

/// Chạy: `PORT=8081 dart run bin/server.dart`
/// `ACCESS_TTL_SEC=30` → access token hết hạn nhanh, để thử luồng refresh.
/// `FAIL_RATE=0.3` / `ACK_LOSS=0.3` / `LATENCY_MS=500` → gây lỗi cho `/trips*`,
/// `/uploads*`, `/incidents*` (thử đồng bộ offline: gửi lại không trùng, không mất).
/// `DROP_AFTER_BYTES=300000` → mỗi PATCH upload chỉ ghi chừng đó byte rồi 500
/// (đứt giữa chunk). `STORAGE_DIR` (mặc định `storage`) → nơi lưu file tải lên.
/// `UPLOAD_TTL_SEC` (mặc định 86400) → phiên tải bị bỏ quá chừng đó thì xoá.
/// `MAX_UPLOAD_MB` / `STORAGE_QUOTA_MB` → giới hạn mỗi file / tổng dung lượng
/// (đặt khi chạy public, xem `render.yaml`).
void main(List<String> args) async {
  final env = Platform.environment;
  final accessTtl = int.tryParse(env['ACCESS_TTL_SEC'] ?? '');
  final auth = AuthApi(
    accessTtl: accessTtl == null
        ? const Duration(minutes: 10)
        : Duration(seconds: accessTtl),
  );

  final trips = TripsApi(ownerOf: auth.phoneOf);
  final uploads = UploadsApi(
    ownerOf: auth.phoneOf,
    storage: Directory(env['STORAGE_DIR'] ?? 'storage'),
    maxSize: _mib(env['MAX_UPLOAD_MB']) ?? 2 << 30,
    quotaBytes: _mib(env['STORAGE_QUOTA_MB']),
    dropAfterBytes: int.tryParse(env['DROP_AFTER_BYTES'] ?? ''),
    sessionTtl: Duration(
      seconds: int.tryParse(env['UPLOAD_TTL_SEC'] ?? '') ?? 86400,
    ),
  );
  final orphans = await uploads.removeOrphanParts();
  if (orphans > 0) print('Removed $orphans orphan upload part(s)');

  final router = Router()
    ..get('/health', (Request _) => Response.ok('ok\n'))
    ..mount('/', trips.router.call)
    ..mount('/', uploads.router.call)
    ..mount('/', auth.router.call);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(
        faults(
          failRate: double.tryParse(env['FAIL_RATE'] ?? '') ?? 0,
          ackLossRate: double.tryParse(env['ACK_LOSS'] ?? '') ?? 0,
          latency: Duration(
            milliseconds: int.tryParse(env['LATENCY_MS'] ?? '') ?? 0,
          ),
          paths: const ['trips', 'uploads', 'incidents'],
        ),
      )
      .addHandler(router.call);

  final port = int.parse(env['PORT'] ?? '8081');
  final server = await serve(handler, InternetAddress.anyIPv4, port);
  print('Server listening on port ${server.port}');
}

int? _mib(String? value) {
  final mb = int.tryParse(value ?? '');
  return mb == null ? null : mb << 20;
}
