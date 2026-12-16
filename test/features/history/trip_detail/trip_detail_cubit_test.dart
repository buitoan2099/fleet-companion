import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/history/trip_detail/bloc/trip_detail_cubit.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockHistory extends Mock implements TripHistoryRepository;

class _MockSync extends Mock implements SyncRepository;

void main() {
  late _MockHistory history;
  late _MockSync sync;

  final t0 = DateTime.utc(2026, 12, 10, 8);
  final summary = TripSummary(id: 'a', startedAt: t0);
  final points = [
    for (var i = 1; i <= 3; i++)
      TrackPoint(
        seq: i,
        lat: 10,
        lng: 106 + i * 0.01,
        recordedAt: t0.add(Duration(seconds: i)),
        speedMps: i * 10,
      ),
  ];

  setUp(() {
    history = _MockHistory();
    sync = _MockSync();
    when(() => history.getTrip('a')).thenAnswer((_) async => Ok(summary));
  });

  blocTest<TripDetailCubit, TripDetailState>(
    'open → thông tin chuyến + lộ trình đã rút gọn',
    setUp: () =>
        when(() => history.loadPoints('a')).thenAnswer((_) async => Ok(points)),
    build: () => TripDetailCubit(history, sync),
    act: (c) => c.open('a'),
    verify: (c) {
      expect(c.state.trip, summary);
      expect(c.state.tripLoaded, isTrue);
      expect(c.state.trackLoading, isFalse);
      expect(c.state.profile?.originalCount, 3);
      expect(c.state.profile?.maxSpeedKmh, closeTo(108, 1e-9));
    },
  );

  blocTest<TripDetailCubit, TripDetailState>(
    'mất mạng khi tải từ server → trackFailure; loadTrack thử lại được',
    setUp: () {
      var calls = 0;
      when(() => history.loadPoints('a')).thenAnswer(
        (_) async => ++calls == 1 ? const Err(NoInternetFailure()) : Ok(points),
      );
    },
    build: () => TripDetailCubit(history, sync),
    act: (c) async {
      await c.open('a');
      expect(c.state.trackFailure, isA<NoInternetFailure>());
      expect(c.state.profile, isNull);
      await c.loadTrack();
    },
    verify: (c) {
      expect(c.state.trackFailure, isNull);
      expect(c.state.profile, isNotNull);
    },
  );

  blocTest<TripDetailCubit, TripDetailState>(
    'không có chuyến → tripLoaded, trip null',
    setUp: () {
      when(() => history.getTrip('x')).thenAnswer((_) async => const Ok(null));
      when(() => history.loadPoints('x')).thenAnswer((_) async => const Ok([]));
    },
    build: () => TripDetailCubit(history, sync),
    act: (c) => c.open('x'),
    verify: (c) {
      expect(c.state.tripLoaded, isTrue);
      expect(c.state.trip, isNull);
    },
  );

  blocTest<TripDetailCubit, TripDetailState>(
    'syncNow → đồng bộ rồi đọc lại thông tin chuyến',
    setUp: () {
      when(() => history.loadPoints('a')).thenAnswer((_) async => const Ok([]));
      when(() => sync.syncNow(force: any(named: 'force')))
          .thenAnswer((_) async {});
    },
    build: () => TripDetailCubit(history, sync),
    act: (c) async {
      await c.open('a');
      when(() => history.getTrip('a'))
          .thenAnswer((_) async => Ok(summary.copyWith(synced: true)));
      await c.syncNow();
    },
    verify: (c) {
      expect(c.state.trip?.synced, isTrue);
      verify(() => sync.syncNow(force: true)).called(1);
    },
  );
}
