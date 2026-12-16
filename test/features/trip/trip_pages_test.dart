import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/features/trip/shared/elapsed_chip.dart';
import 'package:fleet_companion/features/trip/shared/trip_map.dart';
import 'package:fleet_companion/features/trip/shared/trip_pane.dart';
import 'package:fleet_companion/features/trip/shared/trip_sheet.dart';
import 'package:fleet_companion/features/trip/trip/trip_page.dart';
import 'package:fleet_companion/features/trip/trip/widgets/driving_scene.dart';
import 'package:fleet_companion/features/trip/trip_recording/trip_recording_page.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/loading/bloc/loading_cubit.dart';
import 'package:fleet_companion/shared/loading/loading_controller.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:fleet_companion/shared/ui/map/base_map.dart';
import 'package:fleet_companion/shared/ui/widgets/icon_square_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';

class _MockCubit extends MockCubit<TripScreenState> implements TripCubit;

/// Ảnh nền 1×1 trong suốt: test không tải tile qua mạng.
class _NoTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_transparentPng);
}

final _transparentPng = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, //
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, //
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, //
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

final _t0 = DateTime.utc(2026, 12, 9, 8);

TrackPoint _p(int seq, {double? speedMps}) => TrackPoint(
  seq: seq,
  lat: 10 + seq * 0.001,
  lng: 106,
  recordedAt: _t0.add(Duration(seconds: seq * 10)),
  speedMps: speedMps,
);

void main() {
  late _MockCubit cubit;

  setUpAll(
    () => registerFallbackValue(
      const TripSettings(
        notificationTitle: '',
        notificationText: '',
        stopLabel: '',
        interruptedTitle: '',
        interruptedText: '',
      ),
    ),
  );

  setUp(() => cubit = _MockCubit());

  Future<void> pump(
    WidgetTester tester,
    TripScreenState state,
    Widget page,
  ) async {
    when(() => cubit.state).thenReturn(state);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<TripCubit>.value(value: cubit),
          RepositoryProvider.value(value: LoadingController(LoadingCubit())),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    // pump (không pumpAndSettle): chip ĐANG GHI có chấm nhấp nháy lặp mãi.
    await tester.pump();
  }

  group('TripPage (tab)', () {
    testWidgets('không có chuyến → "No active trip" + "Start trip"', (
      tester,
    ) async {
      await pump(tester, const TripScreenState(), const TripPage());

      expect(find.text('No active trip'), findsOneWidget);
      expect(find.text('Start trip'), findsOneWidget);
    });

    testWidgets('đang có chuyến → nút "View current trip"', (tester) async {
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.recording(id: 't1', startedAt: _t0, lastSeq: 0),
        ),
        const TripPage(),
      );

      expect(find.text('View current trip'), findsOneWidget);
      expect(find.text('Start trip'), findsNothing);
    });

    testWidgets('đang ghi: cảnh xe chạy, đồng hồ, 3 chỉ số', (tester) async {
      final points = [_p(1, speedMps: 10), _p(2, speedMps: 10)];
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.recording(id: 't1', startedAt: _t0, lastSeq: 2),
          points: points,
          metrics: TrackMetrics.of(points, startedAt: _t0),
        ),
        const TripPage(),
      );

      final scene = tester.widget<DrivingScene>(find.byType(DrivingScene));
      expect(scene.moving, isTrue);
      expect(scene.speedKmh, 36);
      expect(find.byType(ElapsedChip), findsOneWidget);
      expect(find.text('Speed'), findsOneWidget);
      expect(find.text('36 km/h', findRichText: true), findsWidgets);
    });

    testWidgets('gián đoạn: xe dừng, chip "Interrupted" + lý do', (
      tester,
    ) async {
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.interrupted(
            id: 't1',
            startedAt: _t0,
            lastSeq: 0,
            reason: TripInterruptReason.permission,
          ),
        ),
        const TripPage(),
      );

      expect(
        tester.widget<DrivingScene>(find.byType(DrivingScene)).moving,
        isFalse,
      );
      expect(find.text('Interrupted'), findsOneWidget);
      expect(find.byType(ElapsedChip), findsNothing);
    });

    testWidgets('gián đoạn: bấm Continue (đủ quyền) → resume, không hỏi lại', (
      tester,
    ) async {
      when(cubit.hasLocationPermission).thenAnswer((_) async => true);
      when(cubit.askNotificationsIfNeeded).thenAnswer((_) async {});
      when(() => cubit.resume(any())).thenAnswer((_) async => const Ok(unit));
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.interrupted(
            id: 't1',
            startedAt: _t0,
            lastSeq: 0,
            reason: TripInterruptReason.permission,
          ),
        ),
        const TripPage(),
      );

      expect(find.text('View current trip'), findsNothing);
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump();

      verify(() => cubit.resume(any())).called(1);
    });

    testWidgets('gián đoạn: bấm End → hỏi xác nhận → stop', (tester) async {
      when(cubit.stop).thenAnswer((_) async => const Ok(unit));
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.interrupted(
            id: 't1',
            startedAt: _t0,
            lastSeq: 0,
            reason: TripInterruptReason.killed,
          ),
        ),
        const TripPage(),
      );

      await tester.tap(find.text('End'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.widgetWithText(TextButton, 'End trip'));
      await tester.pump();
      await tester.pump();

      verify(cubit.stop).called(1);
    });
  });

  group('TripPane (màn rộng)', () {
    testWidgets('chưa có chuyến → mời bắt đầu; bắt đầu không mở màn riêng', (
      tester,
    ) async {
      when(cubit.hasLocationPermission).thenAnswer((_) async => true);
      when(cubit.askNotificationsIfNeeded).thenAnswer((_) async {});
      when(() => cubit.start(any())).thenAnswer((_) async => const Ok('t1'));
      await pump(tester, const TripScreenState(), const TripPane());

      expect(find.text('Start trip'), findsOneWidget);
      await tester.tap(find.text('Start trip'));
      await tester.pump();
      await tester.pump();

      verify(() => cubit.start(any())).called(1);
      // Không có GoRouter trong test: nếu còn push màn đang ghi sẽ ném lỗi.
      expect(tester.takeException(), isNull);
    });

    testWidgets('đang ghi → bản đồ + số liệu + nút như màn đang ghi', (
      tester,
    ) async {
      final points = [_p(1), _p(2, speedMps: 10)];
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.recording(id: 't1', startedAt: _t0, lastSeq: 2),
          points: points,
          metrics: TrackMetrics.of(points, startedAt: _t0),
        ),
        TripPane(tileProvider: _NoTiles()),
      );

      expect(find.byType(TripMap), findsOneWidget);
      expect(find.byType(ElapsedChip), findsOneWidget);
      expect(find.text('End'), findsOneWidget);
      expect(find.text('Start trip'), findsNothing);
    });
  });

  group('DrivingScene.pixelsPerSecond', () {
    test('gián đoạn / đứng yên → 0; chưa có GPS → trôi chậm', () {
      expect(DrivingScene.pixelsPerSecond(speedKmh: 60, moving: false), 0);
      expect(DrivingScene.pixelsPerSecond(speedKmh: 0.5, moving: true), 0);
      expect(DrivingScene.pixelsPerSecond(speedKmh: null, moving: true), 40);
    });

    test('theo tốc độ, kẹp 30–400 px/s', () {
      expect(DrivingScene.pixelsPerSecond(speedKmh: 2, moving: true), 30);
      expect(DrivingScene.pixelsPerSecond(speedKmh: 50, moving: true), 200);
      expect(DrivingScene.pixelsPerSecond(speedKmh: 200, moving: true), 400);
    });
  });

  group('TripRecordingPage', () {
    testWidgets('đang ghi: chip đếm giờ, số liệu, Báo sự cố + End', (
      tester,
    ) async {
      final points = [_p(1), _p(2, speedMps: 10)];
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.recording(id: 't1', startedAt: _t0, lastSeq: 2),
          points: points,
          metrics: TrackMetrics.of(points, startedAt: _t0),
        ),
        TripRecordingPage(tileProvider: _NoTiles()),
      );

      expect(find.byType(ElapsedChip), findsOneWidget);
      expect(find.textContaining('RECORDING ·'), findsOneWidget);
      expect(find.text('36 km/h', findRichText: true), findsOneWidget);
      expect(find.text('0.1 km', findRichText: true), findsOneWidget);
      expect(find.text('Report incident'), findsOneWidget);
      expect(find.text('End'), findsOneWidget);
    });

    testWidgets('điện thoại nằm ngang → tấm chỉ số thành cột phải 320', (
      tester,
    ) async {
      final state = TripScreenState(
        status: TripStatus.recording(id: 't1', startedAt: _t0, lastSeq: 0),
      );
      await pump(tester, state, TripRecordingPage(tileProvider: _NoTiles()));
      expect(tester.widget<TripSheet>(find.byType(TripSheet)).side, isFalse);

      // Đổi kích thước giữa chừng như khi xoay máy.
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1;
      // Không pumpAndSettle: chip đếm giờ chạy mãi.
      await tester.pump();
      expect(tester.widget<TripSheet>(find.byType(TripSheet)).side, isTrue);
      expect(tester.getSize(find.byType(TripSheet)).width, 320);
      expect(find.text('End'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chưa có điểm → chip "Waiting for GPS…", số liệu "–"', (
      tester,
    ) async {
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.recording(id: 't1', startedAt: _t0, lastSeq: 0),
        ),
        TripRecordingPage(tileProvider: _NoTiles()),
      );

      expect(find.text('Waiting for GPS…'), findsOneWidget);
      expect(find.text('– km/h', findRichText: true), findsNWidgets(2));
    });

    testWidgets('gián đoạn: chip "Interrupted" + lý do', (tester) async {
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.interrupted(
            id: 't1',
            startedAt: _t0,
            lastSeq: 3,
            reason: TripInterruptReason.terminated,
          ),
        ),
        TripRecordingPage(tileProvider: _NoTiles()),
      );

      expect(find.text('Interrupted'), findsOneWidget);
      expect(
        find.text(
          'The app was closed while recording. Points recorded before that are kept.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('bấm End → hỏi xác nhận; Cancel không dừng', (tester) async {
      await pump(
        tester,
        TripScreenState(
          status: TripStatus.recording(id: 't1', startedAt: _t0, lastSeq: 0),
        ),
        TripRecordingPage(tileProvider: _NoTiles()),
      );

      await tester.tap(find.text('End'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('End trip?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      verifyNever(() => cubit.stop());
    });
  });

  group('TripMap', () {
    Widget map(List<TrackPoint> points) => MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: TripMap(
        points: points,
        topLeading: const SizedBox(),
        tileProvider: _NoTiles(),
      ),
    );

    MapCamera camera(WidgetTester tester) =>
        tester.widget<BaseMap>(find.byType(BaseMap)).controller.camera;

    testWidgets('mở màn chưa có điểm → điểm đầu tiên tới thì tự kéo tới', (
      tester,
    ) async {
      await tester.pumpWidget(map(const []));
      await tester.pump();

      await tester.pumpWidget(map([_p(1)]));
      await tester.pump();

      expect(camera(tester).center.latitude, closeTo(_p(1).lat, 1e-9));
    });

    testWidgets('mở màn đã có điểm → giữa bản đồ là điểm cuối', (tester) async {
      await tester.pumpWidget(map([_p(1), _p(2)]));
      await tester.pump();

      expect(camera(tester).center.latitude, closeTo(_p(2).lat, 1e-9));
    });

    testWidgets(
      'không thu nhỏ quá minZoom (tránh vẽ lặp mỗi bản sao thế giới)',
      (tester) async {
        await tester.pumpWidget(map([_p(1)]));
        await tester.pump();

        final controller =
            tester.widget<BaseMap>(find.byType(BaseMap)).controller
              ..move(const LatLng(10, 106), -2);
        await tester.pump();

        expect(controller.camera.zoom, BaseMap.minZoom);
      },
    );

    testWidgets('bấm nút vị trí sau khi thu nhỏ → về điểm cuối, zoom 16', (
      tester,
    ) async {
      await tester.pumpWidget(map([_p(1), _p(2)]));
      await tester.pump();
      tester
          .widget<BaseMap>(find.byType(BaseMap))
          .controller
          .move(const LatLng(0, 0), 5);
      await tester.pump();

      await tester.tap(find.byType(IconSquareButton));
      await tester.pump();

      expect(camera(tester).center.latitude, closeTo(_p(2).lat, 1e-9));
      expect(camera(tester).zoom, 16);
    });
  });

  group('formatElapsed', () {
    for (final (d, s) in [
      (Duration.zero, '00:00:00'),
      (const Duration(minutes: 24, seconds: 18), '00:24:18'),
      (const Duration(hours: 13, seconds: 5), '13:00:05'),
      (const Duration(seconds: -3), '00:00:00'),
    ]) {
      test('$d → $s', () => expect(formatElapsed(d), s));
    }
  });
}
