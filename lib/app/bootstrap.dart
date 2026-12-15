import 'dart:async';

import 'package:fleet_companion/app/app.dart';
import 'package:fleet_companion/app/config/app_config.dart';
import 'package:fleet_companion/app/di/injection.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/auth/auth.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:fleet_companion/shared/loading/loading_controller.dart';
import 'package:flutter/material.dart';

/// DI trước `runApp` (nhanh: chỉ đăng ký + SharedPreferences, splash native)
/// → App có ngay theme / ngôn ngữ người dùng đã chọn. Việc chậm
/// (đọc phiên) chạy ở màn splash (`SplashCubit`).
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  await configureDependencies(config);
  // Dọn file bằng chứng mồ côi (app chết giữa lúc copy)
  await getIt<EvidenceRepository>().cleanUpFiles();
  // Đăng xuất / phiên hết hạn → ngắt xe (người khác có thể dùng máy) và tắt
  // loading còn treo của request cũ (vé cũ kết thúc muộn bị bỏ qua).
  getIt<AuthRepository>()
      .watchSession()
      .where((s) => s is AuthSignedOut)
      .listen((_) {
        getIt<LoadingController>().reset();
        unawaited(getIt<VehicleRepository>().disconnect());
      });
  // Đồng bộ offline: nghe mạng + dữ liệu mới. Vừa đăng nhập → nhận dữ liệu
  // chưa có chủ rồi chạy ngay (lượt trước có thể đang chờ thử lại vì 401).
  final sync = getIt<SyncRepository>()..start();
  getIt<AuthRepository>().watchSession().listen((s) async {
    if (s is! AuthSignedIn) return;
    await sync.claimUnowned(s.user.id);
    await sync.syncNow(force: true);
  });
  // Cảnh báo từ telemetry: nghe suốt lúc app sống (mọi tab, cả khi màn
  // Cảnh báo chưa mở) để badge và toast có ngay.
  getIt<AlertMonitor>().start();
  runApp(const App());
}
