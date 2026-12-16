import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/alerts/alert_detail/alert_detail_page.dart';
import 'package:fleet_companion/features/alerts/alert_detail/bloc/alert_detail_cubit.dart';
import 'package:fleet_companion/features/alerts/alerts/alerts_page.dart';
import 'package:fleet_companion/features/alerts/alerts/bloc/alerts_cubit.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/loading/bloc/loading_cubit.dart';
import 'package:fleet_companion/shared/loading/loading_controller.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockAlertsCubit extends MockCubit<AlertsState> implements AlertsCubit;

class _MockDetailCubit extends MockCubit<AlertDetailState>
    implements AlertDetailCubit;

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 9, 38).toUtc();
  final yesterday = today.subtract(const Duration(days: 1));
  final dtc = Alert(
    id: 'a1',
    type: AlertType.dtc,
    occurredAt: today,
    code: 'P0301',
    speedKmh: 42,
  );
  final fuel = Alert(
    id: 'a2',
    type: AlertType.lowFuel,
    occurredAt: yesterday,
    read: true,
    fuelPercent: 14,
  );

  Future<void> pump(WidgetTester tester, Widget page) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => page),
        GoRoute(path: '/alerts', builder: (_, _) => const Text('alerts list')),
        GoRoute(
          path: '/alerts/:id',
          builder: (_, s) => Text('alert ${s.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/incident/:id',
          builder: (_, s) => Text('incident ${s.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: LoadingController(LoadingCubit()),
        child: MaterialApp.router(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('AlertsPage', () {
    late _MockAlertsCubit cubit;
    setUp(() => cubit = _MockAlertsCubit());

    Widget page() => BlocProvider<AlertsCubit>.value(
      value: cubit,
      child: const AlertsPage(),
    );

    testWidgets('chưa có cảnh báo → EmptyState', (tester) async {
      when(() => cubit.state).thenReturn(const AlertsState(loading: false));
      await pump(tester, page());
      expect(find.text('No alerts'), findsOneWidget);
    });

    testWidgets('nhóm theo ngày; bấm tile → màn chi tiết', (tester) async {
      when(() => cubit.state)
          .thenReturn(AlertsState(alerts: [dtc, fuel], loading: false));
      await pump(tester, page());

      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('YESTERDAY'), findsOneWidget);
      expect(find.text('Fault code P0301'), findsOneWidget);
      expect(find.text('Cylinder 1 misfire'), findsOneWidget);
      expect(find.text('14% left · ~88 km'), findsOneWidget);

      await tester.tap(find.text('Fault code P0301'));
      await tester.pumpAndSettle();
      expect(find.text('alert a1'), findsOneWidget);
    });

    testWidgets('tab Sự cố → hiện phần router lắp; bấm tab gọi setTab', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(
        AlertsState(
          alerts: [dtc],
          incidents: [
            IncidentOverview(
              incident: Incident(
                id: 'i1',
                type: IncidentType.other,
                occurredAt: today,
              ),
            ),
          ],
          loading: false,
          tab: AlertsTab.incidents,
        ),
      );
      await pump(
        tester,
        BlocProvider<AlertsCubit>.value(
          value: cubit,
          child: AlertsPage(
            incidentTileBuilder: (_, item) =>
                Text('incident ${item.incident.id}'),
          ),
        ),
      );
      expect(find.text('incident i1'), findsOneWidget);
      expect(find.text('Fault code P0301'), findsNothing);

      await tester.tap(find.text('All'));
      verify(() => cubit.setTab(AlertsTab.all)).called(1);
    });

    testWidgets('Tất cả → cảnh báo và sự cố cùng danh sách', (tester) async {
      when(() => cubit.state).thenReturn(
        AlertsState(
          alerts: [dtc],
          incidents: [
            IncidentOverview(
              incident: Incident(
                id: 'i1',
                type: IncidentType.other,
                occurredAt: today.add(const Duration(minutes: 5)),
              ),
            ),
          ],
          loading: false,
        ),
      );
      await pump(
        tester,
        BlocProvider<AlertsCubit>.value(
          value: cubit,
          child: AlertsPage(
            incidentTileBuilder: (_, item) =>
                Text('incident ${item.incident.id}'),
          ),
        ),
      );
      expect(find.text('incident i1'), findsOneWidget);
      expect(find.text('Fault code P0301'), findsOneWidget);
      // Sự cố 09:43 mới hơn cảnh báo 09:38 → đứng trên.
      expect(
        tester.getTopLeft(find.text('incident i1')).dy,
        lessThan(tester.getTopLeft(find.text('Fault code P0301')).dy),
      );
    });

    testWidgets('không lắp danh sách sự cố → chỉ 2 tab', (tester) async {
      when(() => cubit.state)
          .thenReturn(AlertsState(alerts: [dtc], loading: false));
      await pump(tester, page());
      expect(find.text('Incidents'), findsNothing);
    });

    testWidgets('lọc chưa đọc mà đã đọc hết → chữ giải thích', (tester) async {
      when(() => cubit.state).thenReturn(
        AlertsState(alerts: [fuel], loading: false, tab: AlertsTab.unread),
      );
      await pump(tester, page());
      expect(find.text('No unread alerts'), findsOneWidget);
    });

    testWidgets('vuốt trái tile chưa đọc → markRead, tile vẫn còn', (
      tester,
    ) async {
      when(() => cubit.state)
          .thenReturn(AlertsState(alerts: [dtc, fuel], loading: false));
      when(() => cubit.markRead('a1')).thenAnswer((_) async => const Ok(unit));
      await pump(tester, page());

      await tester.drag(find.text('Fault code P0301'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      verify(() => cubit.markRead('a1')).called(1);
      expect(find.text('Fault code P0301'), findsOneWidget);
    });

    testWidgets('"Mark all read" gọi cubit', (tester) async {
      when(() => cubit.state)
          .thenReturn(AlertsState(alerts: [dtc], loading: false));
      when(cubit.markAllRead).thenAnswer((_) async => const Ok(unit));
      await pump(tester, page());

      await tester.tap(find.text('Mark all read'));
      verify(cubit.markAllRead).called(1);
    });
  });

  group('AlertDetailPage', () {
    late _MockDetailCubit cubit;
    setUp(() => cubit = _MockDetailCubit());

    Widget page() => BlocProvider<AlertDetailCubit>.value(
      value: cubit,
      child: const AlertDetailPage(),
    );

    testWidgets('không tồn tại → thông báo + về danh sách', (tester) async {
      when(() => cubit.state).thenReturn(const AlertDetailState(loaded: true));
      await pump(tester, page());

      expect(find.text('This alert no longer exists'), findsOneWidget);
      await tester.tap(find.text('Back to alerts'));
      await tester.pumpAndSettle();
      expect(find.text('alerts list'), findsOneWidget);
    });

    testWidgets('DTC ngoài chuyến: chỉ số, mô tả, không bản đồ / nút chuyến', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(
        AlertDetailState(loaded: true, alert: dtc, trackLoading: false),
      );
      when(cubit.markHandled).thenAnswer((_) async => const Ok(unit));
      await pump(tester, page());

      expect(find.text('Alert details'), findsOneWidget);
      expect(find.text('Fault code P0301'), findsOneWidget);
      expect(find.text('P0301'), findsOneWidget);
      expect(find.text('Cylinder 1 misfire'), findsOneWidget);
      expect(find.text('No location (outside a trip)'), findsOneWidget);
      expect(find.text('View trip'), findsNothing);

      await tester.tap(find.text('Mark handled'));
      verify(cubit.markHandled).called(1);
    });

    testWidgets('đã xử lý → chip giờ xử lý thay nút', (tester) async {
      when(() => cubit.state).thenReturn(
        AlertDetailState(
          loaded: true,
          alert: dtc.copyWith(handledAt: today),
          trackLoading: false,
        ),
      );
      await pump(tester, page());
      expect(find.text('Mark handled'), findsNothing);
      expect(find.textContaining('Handled · '), findsOneWidget);
    });

    testWidgets(
      'bấm "Report incident" → tạo / lấy sự cố rồi mở màn Ghi nhận sự cố',
      (tester) async {
        when(() => cubit.state).thenReturn(
          AlertDetailState(loaded: true, alert: dtc, trackLoading: false),
        );
        when(cubit.incident).thenAnswer((_) async => const Ok('inc1'));
        await pump(tester, page());

        await tester.tap(find.text('Report incident'));
        await tester.pumpAndSettle();
        expect(find.text('incident inc1'), findsOneWidget);
      },
    );
  });
}
