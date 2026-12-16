import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/history/history/bloc/history_bloc.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockHistory extends Mock implements TripHistoryRepository;

class _MockSync extends Mock implements SyncRepository;

void main() {
  late _MockHistory history;
  late _MockSync sync;

  /// "DB": mới nhất trước.
  late List<TripSummary> all;

  final now = DateTime.now();

  TripSummary trip(int i) => TripSummary(
    id: 't$i',
    startedAt: now.subtract(Duration(hours: i)),
    endedAt: now.subtract(Duration(hours: i)).add(const Duration(minutes: 20)),
    distanceM: 1000,
  );

  /// Giả `listTrips` đúng nghĩa: lọc theo `before`, cắt theo `limit`.
  Future<Result<List<TripSummary>>> list(Invocation inv) async {
    final limit = inv.namedArguments[#limit] as int;
    final before = inv.namedArguments[#before] as DateTime?;
    return Ok(
      all
          .where((t) => before == null || t.startedAt.isBefore(before))
          .take(limit)
          .toList(),
    );
  }

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    history = _MockHistory();
    sync = _MockSync();
    all = [for (var i = 0; i < 25; i++) trip(i)];
    when(
      () => history.listTrips(
        limit: any(named: 'limit'),
        before: any(named: 'before'),
      ),
    ).thenAnswer(list);
    when(() => history.tripsSince(any()))
        .thenAnswer((_) async => Ok(all.take(3).toList()));
    when(() => sync.syncNow(force: any(named: 'force')))
        .thenAnswer((_) async {});
  });

  blocTest<HistoryBloc, HistoryState>(
    'Refreshed → trang đầu 20 chuyến, còn trang sau, thẻ tuần',
    build: () => HistoryBloc(history, sync),
    act: (b) => b.add(const HistoryRefreshed()),
    verify: (b) {
      expect(b.state.loading, isFalse);
      expect(b.state.trips, hasLength(20));
      expect(b.state.hasMore, isTrue);
      expect(b.state.week?.tripCount, 3);
      // Lấy dư 1 để biết còn trang sau.
      verify(() => history.listTrips(limit: 21)).called(1);
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'MoreRequested → nối trang sau (đọc trước chuyến cuối), hết trang',
    build: () => HistoryBloc(history, sync),
    act: (b) async {
      b.add(const HistoryRefreshed());
      await b.stream.firstWhere((s) => !s.loading);
      b.add(const HistoryMoreRequested());
    },
    verify: (b) {
      expect(b.state.trips.map((t) => t.id), [
        for (var i = 0; i < 25; i++) 't$i',
      ]);
      expect(b.state.hasMore, isFalse);
      expect(b.state.loadingMore, isFalse);
      verify(() => history.listTrips(limit: 21, before: all[19].startedAt))
          .called(1);
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'MoreRequested liên tục trong lúc đang đọc → chỉ đọc một trang (droppable)',
    build: () => HistoryBloc(history, sync),
    act: (b) async {
      b.add(const HistoryRefreshed());
      await b.stream.firstWhere((s) => !s.loading);
      final slow = Completer<Result<List<TripSummary>>>();
      when(
        () => history.listTrips(
          limit: 21,
          before: any(named: 'before', that: isNotNull),
        ),
      ).thenAnswer((_) => slow.future);
      b
        ..add(const HistoryMoreRequested())
        ..add(const HistoryMoreRequested())
        ..add(const HistoryMoreRequested());
      await Future<void>.delayed(Duration.zero);
      slow.complete(Ok(all.skip(20).toList()));
    },
    verify: (b) {
      expect(b.state.trips, hasLength(25));
      verify(() => history.listTrips(limit: 21, before: all[19].startedAt))
          .called(1);
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'Refreshed sau khi đã cuộn 2 trang → đọc lại đủ 2 trang, không nhảy về đầu',
    build: () => HistoryBloc(history, sync),
    act: (b) async {
      all = [for (var i = 0; i < 50; i++) trip(i)];
      b.add(const HistoryRefreshed());
      await b.stream.firstWhere((s) => !s.loading);
      b.add(const HistoryMoreRequested());
      await b.stream.firstWhere((s) => s.trips.length == 40);
      b.add(const HistoryRefreshed());
    },
    verify: (b) {
      expect(b.state.trips, hasLength(40));
      verify(() => history.listTrips(limit: 41)).called(1);
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'MoreRequested khi đã hết → không đọc',
    build: () => HistoryBloc(history, sync),
    act: (b) async {
      all = [for (var i = 0; i < 5; i++) trip(i)];
      b.add(const HistoryRefreshed());
      await b.stream.firstWhere((s) => !s.loading);
      b.add(const HistoryMoreRequested());
    },
    verify: (_) => verifyNever(
      () => history.listTrips(
        limit: any(named: 'limit'),
        before: any(named: 'before', that: isNotNull),
      ),
    ),
  );

  blocTest<HistoryBloc, HistoryState>(
    'đọc DB lỗi → failure, hết loading',
    setUp: () =>
        when(() => history.listTrips(limit: any(named: 'limit')))
            .thenAnswer((_) async => const Err(StorageFailure())),
    build: () => HistoryBloc(history, sync),
    act: (b) => b.add(const HistoryRefreshed()),
    verify: (b) {
      expect(b.state.loading, isFalse);
      expect(b.state.failure, isA<StorageFailure>());
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'SyncRequested → syncNow(force) rồi đọc lại; syncing tắt sau cùng',
    build: () => HistoryBloc(history, sync),
    act: (b) => b.add(const HistorySyncRequested()),
    verify: (b) {
      expect(b.state.syncing, isFalse);
      expect(b.state.trips, hasLength(20));
      verifyInOrder([
        () => sync.syncNow(force: true),
        () => history.listTrips(limit: 21),
      ]);
    },
  );
}
