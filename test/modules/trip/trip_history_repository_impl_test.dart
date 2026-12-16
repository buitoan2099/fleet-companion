import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/trip/data/models/trip_upload_dto.dart';
import 'package:fleet_companion/modules/trip/data/repositories/trip_history_repository_impl.dart';
import 'package:fleet_companion/modules/trip/data/sources/local/trip_local_source.dart';
import 'package:fleet_companion/modules/trip/data/sources/remote/trip_remote_source.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_current_user.dart';

class _MockApi extends Mock implements TripRemoteSource;

void main() {
  late AppDatabase db;
  late _MockApi api;
  late TripHistoryRepositoryImpl repo;
  late FakeCurrentUser user;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    api = _MockApi();
    user = FakeCurrentUser();
    repo = TripHistoryRepositoryImpl(TripLocalSource(db), api, user);
  });

  tearDown(() => db.close());

  final t0 = DateTime.utc(2026, 12, 10, 8);

  Future<void> trip(
    String id, {
    int hour = 0,
    String status = 'finished',
    int lastSeq = 0,
    int syncedSeq = 0,
    int metaVersion = 1,
    int syncedMetaVersion = 1,
    String? reason,
    String? owner = 'u1',
  }) => db
      .into(db.tripRecords)
      .insert(
        TripRecordsCompanion.insert(
          id: id,
          startedAtMs: t0.add(Duration(hours: hour)).millisecondsSinceEpoch,
          endedAtMs: Value(
            t0.add(Duration(hours: hour, minutes: 30)).millisecondsSinceEpoch,
          ),
          status: status,
          distanceM: const Value(12400),
          interruptReason: Value(reason),
          lastSeq: Value(lastSeq),
          syncedSeq: Value(syncedSeq),
          metaVersion: Value(metaVersion),
          syncedMetaVersion: Value(syncedMetaVersion),
          ownerId: Value(owner),
        ),
      );

  Future<void> point(String tripId, int seq) => db
      .into(db.tripPoints)
      .insert(
        TripPointsCompanion.insert(
          tripId: tripId,
          seq: seq,
          lat: 10,
          lng: 106,
          recordedAtMs: t0.millisecondsSinceEpoch + seq * 1000,
        ),
      );

  test('listTrips: chỉ chuyến finished, mới nhất trước, theo limit', () async {
    await trip('a', hour: 1);
    await trip('b', hour: 3);
    await trip('c', hour: 2);
    await trip('rec', hour: 4, status: 'recording');
    await trip('int', hour: 5, status: 'interrupted');

    final trips = (await repo.listTrips(limit: 2)).valueOrNull!;

    expect(trips.map((t) => t.id), ['b', 'c']);
  });

  test('listTrips(before): trang sau theo mốc giờ bắt đầu', () async {
    for (var h = 0; h < 5; h++) {
      await trip('t$h', hour: h);
    }
    final first = (await repo.listTrips(limit: 2)).valueOrNull!;
    // Chuyến mới kết thúc giữa hai lần đọc: trang sau không lặp chuyến cũ.
    await trip('new', hour: 9);

    final next = (await repo.listTrips(
      limit: 2,
      before: first.last.startedAt,
    )).valueOrNull!;

    expect(first.map((t) => t.id), ['t4', 't3']);
    expect(next.map((t) => t.id), ['t2', 't1']);
  });

  test('getTrip: có / không có', () async {
    await trip('a');

    expect((await repo.getTrip('a')).valueOrNull?.id, 'a');
    expect((await repo.getTrip('x')).valueOrNull, isNull);
  });

  test('toSummary: synced, gián đoạn, thời lượng', () async {
    await trip('ok', lastSeq: 10, syncedSeq: 10);
    await trip('points', hour: 1, lastSeq: 10, syncedSeq: 4);
    await trip('meta', hour: 2, metaVersion: 3, syncedMetaVersion: 2);
    await trip('cut', hour: 3, reason: 'killed');
    await trip('new', hour: 4, reason: 'something_new');

    final byId = {
      for (final t in (await repo.listTrips(limit: 10)).valueOrNull!) t.id: t,
    };

    expect(byId['ok']!.synced, isTrue);
    expect(byId['ok']!.pointCount, 10);
    expect(byId['ok']!.duration, const Duration(minutes: 30));
    expect(byId['ok']!.distanceKm, closeTo(12.4, 1e-9));
    expect(byId['points']!.synced, isFalse);
    expect(byId['meta']!.synced, isFalse);
    expect(byId['cut']!.interruptReason, TripInterruptReason.killed);
    expect(byId['new']!.interruptReason, TripInterruptReason.unknown);
  });

  test('tripsSince: từ mốc trở đi', () async {
    await trip('old');
    await trip('new', hour: 5);

    final trips = (await repo.tripsSince(t0.add(const Duration(hours: 1))))
        .valueOrNull!;

    expect(trips.map((t) => t.id), ['new']);
  });

  test(
    'loadPoints: còn trên máy → đọc DB theo seq, không gọi server',
    () async {
      await trip('a', lastSeq: 3);
      await point('a', 2);
      await point('a', 1);
      await point('a', 3);

      final points = (await repo.loadPoints('a')).valueOrNull!;

      expect(points.map((p) => p.seq), [1, 2, 3]);
      verifyNever(() => api.getPoints(any()));
    },
  );

  test(
    'loadPoints: điểm đã bị dọn → tải từ server, không ghi lại DB',
    () async {
      await trip('a', lastSeq: 2, syncedSeq: 2);
      when(() => api.getPoints('a')).thenAnswer(
        (_) async => const [
          TrackPointUploadDto(seq: 1, lat: 10, lng: 106, recordedAtMs: 1000),
          TrackPointUploadDto(seq: 2, lat: 10, lng: 106.1, recordedAtMs: 2000),
        ],
      );

      final points = (await repo.loadPoints('a')).valueOrNull!;

      expect(points.map((p) => p.seq), [1, 2]);
      expect(points.last.lng, 106.1);
      expect(await db.select(db.tripPoints).get(), isEmpty);
    },
  );

  test('loadPoints: điểm đã bị dọn + mất mạng → NoInternetFailure', () async {
    await trip('a', lastSeq: 2, syncedSeq: 2);
    when(() => api.getPoints('a')).thenAnswer(
      (_) async => throw DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repo.loadPoints('a');

    expect(result, isA<Err<List<TrackPoint>>>());
    expect((result as Err).failure, isA<NoInternetFailure>());
  });

  test('loadPoints: chuyến không có điểm → rỗng, không gọi server', () async {
    await trip('a');

    expect((await repo.loadPoints('a')).valueOrNull, isEmpty);
    verifyNever(() => api.getPoints(any()));
  });

  test('chỉ chuyến của người đang đăng nhập; chưa đăng nhập → rỗng', () async {
    await trip('mine', hour: 1);
    await trip('other', hour: 2, owner: 'u2');
    await trip('none', hour: 3, owner: null);

    expect(
      [for (final t in (await repo.listTrips(limit: 10)).valueOrNull!) t.id],
      ['mine'],
    );
    expect(
      [for (final t in (await repo.tripsSince(t0)).valueOrNull!) t.id],
      ['mine'],
    );
    expect((await repo.getTrip('other')).valueOrNull, isNull);

    user.id = null;
    expect((await repo.listTrips(limit: 10)).valueOrNull, isEmpty);
    expect((await repo.getTrip('mine')).valueOrNull, isNull);
  });
}
