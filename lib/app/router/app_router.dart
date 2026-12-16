import 'dart:async';

import 'package:fleet_companion/app/config/app_config.dart';
import 'package:fleet_companion/app/di/injection.dart';
import 'package:fleet_companion/features/alerts/alert_detail/alert_detail_page.dart';
import 'package:fleet_companion/features/alerts/alert_detail/bloc/alert_detail_cubit.dart';
import 'package:fleet_companion/features/alerts/alerts/alerts_page.dart';
import 'package:fleet_companion/features/alerts/alerts/bloc/alerts_cubit.dart';
import 'package:fleet_companion/features/alerts/badge/alert_badge_scope.dart';
import 'package:fleet_companion/features/alerts/badge/bloc/alert_badge_cubit.dart';
import 'package:fleet_companion/features/connection/bloc/connection_cubit.dart';
import 'package:fleet_companion/features/connection/connection_page.dart';
import 'package:fleet_companion/features/dashboard/bloc/dashboard_cubit.dart';
import 'package:fleet_companion/features/dashboard/dashboard_page.dart';
import 'package:fleet_companion/features/history/history/bloc/history_bloc.dart';
import 'package:fleet_companion/features/history/history/history_page.dart';
import 'package:fleet_companion/features/history/trip_detail/bloc/trip_detail_cubit.dart';
import 'package:fleet_companion/features/history/trip_detail/trip_detail_page.dart';
import 'package:fleet_companion/features/incident/incident_report/bloc/incident_report_cubit.dart';
import 'package:fleet_companion/features/incident/incident_report/incident_report_page.dart';
import 'package:fleet_companion/features/incident/shared/incident_tile.dart';
import 'package:fleet_companion/features/incident/upload_indicator/bloc/upload_indicator_cubit.dart';
import 'package:fleet_companion/features/incident/upload_indicator/upload_indicator.dart';
import 'package:fleet_companion/features/login/bloc/login_cubit.dart';
import 'package:fleet_companion/features/login/login_page.dart';
import 'package:fleet_companion/features/onboarding/bloc/location_permission_cubit.dart';
import 'package:fleet_companion/features/onboarding/location_permission_page.dart';
import 'package:fleet_companion/features/settings/bloc/settings_cubit.dart';
import 'package:fleet_companion/features/settings/bloc/sync_status_cubit.dart';
import 'package:fleet_companion/features/settings/settings_page.dart';
import 'package:fleet_companion/features/splash/bloc/splash_cubit.dart';
import 'package:fleet_companion/features/splash/splash_page.dart';
import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/features/trip/shared/trip_pane.dart';
import 'package:fleet_companion/features/trip/trip/trip_page.dart';
import 'package:fleet_companion/features/trip/trip_recording/trip_recording_page.dart';
import 'package:fleet_companion/modules/auth/auth.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/ui/adaptive_scaffold.dart';
import 'package:fleet_companion/shared/ui/responsive/two_pane.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// [auth] quyết định vào app hay về màn đăng nhập; [refresh] báo router chạy
/// lại `redirect` khi phiên đổi (đăng nhập, đăng xuất, phiên hết hạn).
GoRouter createRouter(AuthRepository auth, Listenable refresh) => GoRouter(
  initialLocation: RoutePaths.splash,
  refreshListenable: refresh,
  redirect: (context, state) {
    // Splash tự đi tiếp khi đọc xong phiên; trong lúc đó không chuyển hướng.
    if (state.matchedLocation == RoutePaths.splash) return null;
    final atLogin = state.matchedLocation == RoutePaths.login;
    if (auth.session is! AuthSignedIn) return atLogin ? null : RoutePaths.login;
    return atLogin ? RoutePaths.dashboard : null;
  },
  routes: [
    GoRoute(
      path: RoutePaths.splash,
      builder: (context, state) => BlocProvider(
        create: (_) {
          final cubit = getIt<SplashCubit>();
          unawaited(cubit.start());
          return cubit;
        },
        child: const SplashPage(),
      ),
    ),
    GoRoute(
      path: RoutePaths.login,
      builder: (context, state) => BlocProvider(
        create: (_) => getIt<LoginCubit>(),
        child: const LoginPage(),
      ),
    ),
    StatefulShellRoute.indexedStack(
      // Badge cảnh báo chưa đọc + toast cảnh báo mới: sống cùng khung tab.
      builder: (context, state, shell) => BlocProvider(
        create: (_) => getIt<AlertBadgeCubit>(),
        child: AlertBadgeScope(
          builder: (context, unread) => AdaptiveScaffold(
            shell: shell,
            badges: {
              _alertsTab: TabBadge(
                count: unread,
                semanticLabel: context.lang.alertsUnreadSemantics(unread),
              ),
            },
            // Nút nổi đang tải bằng chứng – trên mọi tab, không ở màn toàn màn.
            overlay: BlocProvider(
              create: (_) => getIt<UploadIndicatorCubit>(),
              child: const UploadIndicator(),
            ),
          ),
        ),
      ),
      branches: [
        // Cubit tạo ở lớp app (biết DI); feature chỉ đọc qua context.
        // indexedStack giữ nhánh sống → Cubit và kết nối xe không mất khi đổi tab.
        _branch(
          RoutePaths.dashboard,
          MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<DashboardCubit>()),
              // Lazy: chỉ tạo khi màn rộng hiện pane chuyến đi.
              BlocProvider(create: (_) => getIt<TripCubit>()),
            ],
            // Màn rộng: bảng điều khiển trái 400 + chuyến đi (bản đồ) phải.
            // Ghép ở app/ vì hai feature không import lẫn nhau.
            child: const TwoPane(
              primary: DashboardPage(),
              secondary: TripPane(),
            ),
          ),
        ),
        _branch(
          RoutePaths.trip,
          BlocProvider(
            create: (_) => getIt<TripCubit>(),
            child: const TripPage(),
          ),
        ),
        // Nghe danh sách liên tục (stream) – nhánh giữ sống nên Cubit cũng vậy.
        _branch(
          RoutePaths.alerts,
          BlocProvider(
            create: (_) => getIt<AlertsCubit>(),
            child: AlertsPage(
              incidentTileBuilder: (_, item) => IncidentTile(item: item),
            ),
          ),
        ),
        _branch(
          RoutePaths.history,
          BlocProvider(
            // Màn tự gửi HistoryRefreshed mỗi khi hiện lên (kể cả lần đầu).
            create: (_) => getIt<HistoryBloc>(),
            child: const HistoryPage(detailBuilder: _tripDetail),
          ),
        ),
        _branch(
          RoutePaths.settings,
          MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<SettingsCubit>()),
              BlocProvider(create: (_) => getIt<SyncStatusCubit>()),
            ],
            // Ghép ở app/ → feature không phụ thuộc plugin / AppConfig.
            child: SettingsPage(version: _versionLabel()),
          ),
        ),
      ],
    ),
    // Ngoài khung tab: màn tác vụ (làm xong rồi quay về), nằm trên navigator
    // gốc → push che cả thanh điều hướng.
    GoRoute(
      path: RoutePaths.connection,
      builder: (context, state) => BlocProvider(
        create: (_) => getIt<ConnectionCubit>(),
        child: const ConnectionPage(),
      ),
    ),
    GoRoute(
      path: RoutePaths.locationPermission,
      builder: (context, state) => BlocProvider(
        create: (_) => getIt<LocationPermissionCubit>(),
        child: const LocationPermissionPage(),
      ),
    ),
    // Ghi nhận sự cố: tạo sự cố mới (từ màn đang ghi) – khai báo trước `/incident/:id`.
    GoRoute(
      path: RoutePaths.incidentNew,
      builder: (context, state) {
        final q = state.uri.queryParameters;
        return BlocProvider(
          create: (_) {
            final cubit = getIt<IncidentReportCubit>();
            unawaited(
              cubit.create(
                tripId: q['tripId'],
                lat: double.tryParse(q['lat'] ?? ''),
                lng: double.tryParse(q['lng'] ?? ''),
              ),
            );
            return cubit;
          },
          child: const IncidentReportPage(),
        );
      },
    ),
    GoRoute(
      path: RoutePaths.incidentPattern,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            getIt<IncidentReportCubit>()..open(state.pathParameters['id']!),
        child: const IncidentReportPage(),
      ),
    ),
    // Chi tiết cảnh báo: ngoài khung tab, push từ danh sách hoặc toast cảnh báo mới.
    GoRoute(
      path: RoutePaths.alertPattern,
      builder: (context, state) => BlocProvider(
        create: (_) {
          final cubit = getIt<AlertDetailCubit>();
          unawaited(cubit.open(state.pathParameters['id']!));
          return cubit;
        },
        child: const AlertDetailPage(),
      ),
    ),
    // Chi tiết chuyến: ngoài khung tab (che thanh điều hướng, nút quay lại riêng).
    GoRoute(
      path: RoutePaths.historyTripPattern,
      builder: (context, state) =>
          _tripDetail(state.pathParameters['id']!, showBack: true),
    ),
    // Cubit riêng của màn (trạng thái chuyến nằm ở TripRepository, dùng chung).
    GoRoute(
      path: RoutePaths.tripRecording,
      builder: (context, state) => BlocProvider(
        create: (_) => getIt<TripCubit>(),
        child: const TripRecordingPage(),
      ),
    ),
  ],
);

/// Chi tiết chuyến: màn riêng (có nút quay lại) hoặc pane phải của Lịch sử.
Widget _tripDetail(String id, {bool showBack = false}) => BlocProvider(
  create: (_) {
    final cubit = getIt<TripDetailCubit>();
    unawaited(cubit.open(id));
    return cubit;
  },
  child: TripDetailPage(showBack: showBack),
);

/// Vị trí tab Cảnh báo trong `branches` (badge số chưa đọc).
const _alertsTab = 2;

StatefulShellBranch _branch(String path, Widget page) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => page)],
);

/// "1.0.0 (dev)" – phiên bản từ pubspec + flavor.
String _versionLabel() =>
    '${getIt<PackageInfo>().version} (${getIt<AppConfig>().flavor.name})';
