import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/trip/data/mappers/trip_row_mappers.dart';
import 'package:fleet_companion/modules/trip/data/models/trip_upload_dto.dart';
import 'package:fleet_companion/modules/trip/data/repositories/trip_sync_repository_impl.dart';
import 'package:fleet_companion/modules/trip/data/sources/remote/trip_remote_source.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vehicle_link/vehicle_link.dart' as link;

import '../../helpers/fake_current_user.dart';

class _MockTrips extends Mock implements TripRepository;

class _MockClient extends Mock implements link.VehicleLinkClient;

class _MockApi extends Mock implements TripRemoteSource;

final _t0 = DateTime.utc(2026, 12, 9, 8);

TrackPoint _p(int seq) => TrackPoint(
  seq: seq,
  // ~11 m mỗi điểm theo vĩ độ → quãng đường > 0.
  lat: 10 + seq * 0.0001,
  lng: 106,
  recordedAt: _t0.add(Duration(seconds: seq)),
  accuracyM: 5,
);

DioException _dio(int? status) => DioException(
  requestOptions: RequestOptions(),
  type: status == null
      ? DioExceptionType.connectionError
      : DioExceptionType.badResponse,
  response: status == null
      ? null
      : Response(requestOptions: RequestOptions(), statusCode: status),
);

void main() {
  late AppDatabase db;
  late _MockTrips trips;
  late _MockClient client;
  late _MockApi api;
  late StreamController<TripStatus?> status;
  late TripSyncRepositoryImpl repo;
  late FakeCurrentUser user;

  /// Journal giả của native: tripId → điểm.
  late Map<String, List<TrackPoint>> journal;
  TripStatus? current;

  setUpAll(() {
    registerFallbackValue(TripUploadDto(startedAt: _t0, status: 'recording'));
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    trips = _MockTrips();
    client = _MockClient();
    api = _MockApi();
    status = StreamController<TripStatus?>.broadcast();
    journal = {};
    current = null;
    user = FakeCurrentUser();

    when(() => trips.watchStatus()).thenAnswer((_) => status.stream);
    when(() => trips.refresh()).thenAnswer((_) async => Ok(current));
    when(
      () => trips.readPoints(
        any(),
        afterSeq: any(named: 'afterSeq'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((inv) async {
      final id = inv.positionalArguments.first as String;
      final after = inv.namedArguments[#afterSeq] as int;
      final limit = inv.namedArguments[#limit] as int;
      return Ok(
        (journal[id] ?? const <TrackPoint>[])
            .where((p) => p.seq > after)
            .take(limit)
            .toList(),
      );
    });
    when(() => client.listTripJournals())
        .thenAnswer((_) async => journal.keys.toList());
    when(() => client.deleteTripJournal(any())).thenAnswer((inv) async {
      journal.remove(inv.positionalArguments.first);
    });
  });

  tearDown(() async {
    await repo.dispose();
    await status.close();
    await db.close();
  });

  TripSyncRepositoryImpl build({int batchSize = 500}) =>
      repo = TripSyncRepositoryImpl.withOptions(
        db,
        trips,
        client,
        api,
        user,
        now: () => _t0.add(const Duration(hours: 1)),
        importEvery: const Duration(hours: 1),
        batchSize: batchSize,
      );

  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await pumpEventQueue();
      await repo.idle();
    }
  }

  Future<TripRow?> row(String id) => (db.select(
    db.tripRecords,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<int>> seqs(String id) async => [
    for (final p
        in await (db.select(db.tripPoints)
              ..where((p) => p.tripId.equals(id))
              ..orderBy([(p) => OrderingTerm(expression: p.seq)]))
            .get())
      p.seq,
  ];

  TripStatus recording(String id) =>
      TripStatus.recording(id: id, startedAt: _t0, lastSeq: 0);

  /// Native đổi trạng thái: `refresh()` và stream cùng trả [next].
  void nativeStatus(TripStatus? next) {
    current = next;
    status.add(next);
  }

  group('nhập journal', () {
    test('đang ghi → tạo chuyến + nhập điểm; nhập lại không trùng', () async {
      journal['t1'] = [_p(1), _p(2), _p(3)];
      build();
      nativeStatus(recording('t1'));
      await settle();

      expect(await seqs('t1'), [1, 2, 3]);
      expect((await row('t1'))!.lastSeq, 3);

      journal['t1']!.addAll([_p(4), _p(5)]);
      nativeStatus(recording('t1'));
      nativeStatus(recording('t1'));
      await settle();
      expect(await seqs('t1'), [1, 2, 3, 4, 5]);
    });

    test('kết thúc → nhập hết, finished + quãng đường, xoá journal', () async {
      journal['t1'] = [_p(1), _p(2)];
      build();
      nativeStatus(recording('t1'));
      await settle();
      journal['t1']!.add(_p(3));

      nativeStatus(null);
      await settle();

      final r = (await row('t1'))!;
      expect(await seqs('t1'), [1, 2, 3]);
      expect(r.status, 'finished');
      expect(r.distanceM, greaterThan(20));
      expect(r.endedAtMs, isNotNull);
      expect(r.journalDeleted, isTrue);
      verify(() => client.deleteTripJournal('t1')).called(1);
    });

    test('gián đoạn → interrupted + lý do, giữ journal', () async {
      journal['t1'] = [_p(1)];
      build();
      nativeStatus(
        TripStatus.interrupted(
          id: 't1',
          startedAt: _t0,
          lastSeq: 1,
          reason: TripInterruptReason.killed,
        ),
      );
      await settle();

      final r = (await row('t1'))!;
      expect(r.status, 'interrupted');
      expect(r.interruptReason, 'killed');
      verifyNever(() => client.deleteTripJournal(any()));
    });

    test(
      'ghi tiếp sau gián đoạn → recording, bỏ lý do, nối điểm mới',
      () async {
        journal['t1'] = [_p(1), _p(2)];
        build();
        nativeStatus(
          TripStatus.interrupted(
            id: 't1',
            startedAt: _t0,
            lastSeq: 2,
            reason: TripInterruptReason.permission,
          ),
        );
        await settle();
        final interruptedVersion = (await row('t1'))!.metaVersion;

        journal['t1'] = [_p(1), _p(2), _p(3)];
        nativeStatus(recording('t1'));
        await settle();

        final r = (await row('t1'))!;
        expect(r.status, 'recording');
        expect(r.interruptReason, isNull);
        expect(r.metaVersion, greaterThan(interruptedVersion));
        expect(await seqs('t1'), [1, 2, 3]);
      },
    );

    group('thời gian dừng', () {
      final stoppedAt = _t0.add(const Duration(minutes: 10));
      TripStatus interrupted({Duration paused = Duration.zero}) =>
          TripStatus.interrupted(
            id: 't1',
            startedAt: _t0,
            lastSeq: 1,
            reason: TripInterruptReason.killed,
            paused: paused,
            interruptedAt: stoppedAt,
          );

      test('gián đoạn → lưu giờ dừng ghi + paused', () async {
        journal['t1'] = [_p(1)];
        build();
        nativeStatus(interrupted(paused: const Duration(minutes: 2)));
        await settle();

        final r = (await row('t1'))!;
        expect(r.endedAtMs, stoppedAt.millisecondsSinceEpoch);
        expect(r.pausedMs, const Duration(minutes: 2).inMilliseconds);
      });

      test(
        'ghi tiếp → bỏ giờ dừng, lưu paused mới, tăng metaVersion',
        () async {
          journal['t1'] = [_p(1)];
          build();
          nativeStatus(interrupted());
          await settle();
          final before = (await row('t1'))!.metaVersion;

          nativeStatus(
            TripStatus.recording(
              id: 't1',
              startedAt: _t0,
              lastSeq: 1,
              paused: const Duration(minutes: 5),
            ),
          );
          await settle();

          final r = (await row('t1'))!;
          expect(r.endedAtMs, isNull);
          expect(r.pausedMs, const Duration(minutes: 5).inMilliseconds);
          expect(r.metaVersion, greaterThan(before));
        },
      );

      test(
        'paused đổi khi vẫn đang ghi → lưu; không đổi → không gửi thừa',
        () async {
          build();
          nativeStatus(recording('t1'));
          await settle();
          final v1 = (await row('t1'))!.metaVersion;

          nativeStatus(recording('t1'));
          await settle();
          expect((await row('t1'))!.metaVersion, v1);

          nativeStatus(
            TripStatus.recording(
              id: 't1',
              startedAt: _t0,
              lastSeq: 0,
              paused: const Duration(minutes: 1),
            ),
          );
          await settle();
          final r = (await row('t1'))!;
          expect(r.pausedMs, const Duration(minutes: 1).inMilliseconds);
          expect(r.metaVersion, v1 + 1);
        },
      );

      test(
        'kết thúc khi đang gián đoạn → giờ kết thúc = giờ dừng ghi',
        () async {
          journal['t1'] = [_p(1)];
          build();
          nativeStatus(interrupted());
          await settle();

          nativeStatus(null);
          await settle();

          final r = (await row('t1'))!;
          expect(r.status, 'finished');
          expect(r.endedAtMs, stoppedAt.millisecondsSinceEpoch);
          expect(r.toSummary().duration, const Duration(minutes: 10));
        },
      );

      test('kết thúc sau khi ghi tiếp → thời lượng trừ paused', () async {
        journal['t1'] = [_p(1)];
        build();
        nativeStatus(
          TripStatus.recording(
            id: 't1',
            startedAt: _t0,
            lastSeq: 1,
            paused: const Duration(minutes: 20),
          ),
        );
        await settle();

        nativeStatus(null);
        await settle();

        // now() = _t0 + 1 h → 60 − 20 phút.
        expect(
          (await row('t1'))!.toSummary().duration,
          const Duration(minutes: 40),
        );
        expect(
          (await row('t1'))!.toUploadDto().pausedMs,
          const Duration(minutes: 20).inMilliseconds,
        );
      });
    });

    test(
      'mở app: journal sót (không phải chuyến đang ghi) → nhập + xoá',
      () async {
        journal['old'] = [_p(1), _p(2)];
        journal['live'] = [_p(1)];
        current = recording('live');
        build();
        await settle();

        final old = (await row('old'))!;
        expect(old.status, 'finished');
        expect(old.startedAtMs, _p(1).recordedAt.millisecondsSinceEpoch);
        expect(await seqs('old'), [1, 2]);
        expect(journal.keys, ['live']);
      },
    );

    test('đọc journal lỗi → không xoá journal, lần sau nhập tiếp', () async {
      journal['t1'] = [_p(1)];
      build();
      nativeStatus(recording('t1'));
      await settle();
      when(
        () => trips.readPoints(
          any(),
          afterSeq: any(named: 'afterSeq'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const Err(NativeFailure('io')));

      nativeStatus(null);
      await settle();

      expect((await row('t1'))!.journalDeleted, isFalse);
      verifyNever(() => client.deleteTripJournal(any()));
    });
  });

  group('gửi server', () {
    Future<void> recorded(List<int> seqList) async {
      journal['t1'] = [for (final s in seqList) _p(s)];
      build(batchSize: 2);
      nativeStatus(recording('t1'));
      await settle();
    }

    test(
      'thông tin chuyến trước, rồi điểm theo lô; ackSeq → syncedSeq',
      () async {
        await recorded([1, 2, 3]);
        when(() => api.putTrip(any(), any())).thenAnswer((_) async {});
        when(() => api.putPoints(any(), any())).thenAnswer(
          (inv) async =>
              (inv.positionalArguments[1] as List<TrackPointUploadDto>)
                  .last
                  .seq,
        );

        expect((await repo.pendingUploads()).valueOrNull, ['t1']);
        expect((await repo.uploadStep('t1')).valueOrNull, isTrue); // meta
        verify(() => api.putTrip('t1', any())).called(1);
        expect((await repo.uploadStep('t1')).valueOrNull, isTrue); // 1–2
        expect((await repo.uploadStep('t1')).valueOrNull, isFalse); // 3
        expect((await row('t1'))!.syncedSeq, 3);
        expect((await repo.pendingUploads()).valueOrNull, isEmpty);

        final batches = verify(() => api.putPoints('t1', captureAny()))
            .captured;
        expect(
          [
            for (final b in batches)
              [for (final p in b as List<TrackPointUploadDto>) p.seq],
          ],
          [
            [1, 2],
            [3],
          ],
        );
      },
    );

    test('mất mạng → Err, trạng thái giữ nguyên để gửi lại', () async {
      await recorded([1, 2]);
      when(() => api.putTrip(any(), any())).thenAnswer((_) async {});
      await repo.uploadStep('t1');
      when(() => api.putPoints(any(), any()))
          .thenAnswer((_) async => throw _dio(null));

      final result = await repo.uploadStep('t1');

      expect(result.failureOrNull, isA<NoInternetFailure>());
      expect((await row('t1'))!.syncedSeq, 0);
    });

    test(
      'server mất phản hồi rồi nhận lại cùng lô → ackSeq như cũ, không trùng',
      () async {
        await recorded([1, 2]);
        when(() => api.putTrip(any(), any())).thenAnswer((_) async {});
        await repo.uploadStep('t1');
        var calls = 0;
        when(() => api.putPoints(any(), any())).thenAnswer((_) async {
          // Lần 1: server đã ghi nhưng phản hồi mất (502).
          if (calls++ == 0) throw _dio(502);
          return 2;
        });

        expect(
          (await repo.uploadStep('t1')).failureOrNull,
          isA<ServerFailure>(),
        );
        expect((await repo.uploadStep('t1')).valueOrNull, isFalse);
        expect((await row('t1'))!.syncedSeq, 2);
      },
    );

    test('server không có chuyến (404) → gửi lại từ đầu', () async {
      await recorded([1, 2]);
      when(() => api.putTrip(any(), any())).thenAnswer((_) async {});
      when(() => api.putPoints(any(), any())).thenAnswer((_) async => 2);
      await repo.uploadStep('t1');
      await repo.uploadStep('t1');
      expect((await repo.pendingUploads()).valueOrNull, isEmpty);

      journal['t1']!.add(_p(3));
      nativeStatus(recording('t1'));
      await settle();
      when(() => api.putPoints(any(), any()))
          .thenAnswer((_) async => throw _dio(404));

      expect((await repo.uploadStep('t1')).valueOrNull, isTrue);
      final r = (await row('t1'))!;
      expect([r.syncedSeq, r.syncedMetaVersion], [0, 0]);
    });

    test(
      'server không tiến (thiếu điểm giữa chừng) → lỗi 409, không lặp',
      () async {
        await recorded([1, 2]);
        when(() => api.putTrip(any(), any())).thenAnswer((_) async {});
        when(() => api.putPoints(any(), any())).thenAnswer((_) async => 0);
        await repo.uploadStep('t1');

        final result = await repo.uploadStep('t1');

        expect(
          result.failureOrNull,
          isA<RequestFailure>().having((f) => f.statusCode, 'status', 409),
        );
      },
    );

    test('đổi trạng thái trong lúc đang gửi → vẫn còn việc gửi lại', () async {
      await recorded([1]);
      when(() => api.putTrip(any(), any())).thenAnswer((_) async {
        nativeStatus(
          TripStatus.interrupted(
            id: 't1',
            startedAt: _t0,
            lastSeq: 1,
            reason: TripInterruptReason.permission,
          ),
        );
        await settle();
      });

      await repo.uploadStep('t1');

      final r = (await row('t1'))!;
      expect(r.metaVersion, greaterThan(r.syncedMetaVersion));
    });
  });

  test(
    'deleteTripJournal lỗi (TRIP_ACTIVE) → giữ cờ, lần sau xoá lại',
    () async {
      journal['t1'] = [_p(1)];
      when(
        () => client.deleteTripJournal(any()),
      ).thenAnswer((_) async => throw PlatformException(code: 'TRIP_ACTIVE'));
      build();
      nativeStatus(recording('t1'));
      await settle();
      nativeStatus(null);
      await settle();

      expect((await row('t1'))!.journalDeleted, isFalse);
    },
  );

  group('dọn điểm cũ khi mở app', () {
    final now = _t0.add(const Duration(hours: 1));

    /// Chuyến đã kết thúc có sẵn trong DB (không có journal).
    Future<void> seedTrip(
      String id, {
      required DateTime endedAt,
      bool synced = true,
      bool metaSynced = true,
      bool journalDeleted = true,
    }) async {
      await db
          .into(db.tripRecords)
          .insert(
            TripRecordsCompanion.insert(
              id: id,
              startedAtMs: endedAt
                  .subtract(const Duration(hours: 1))
                  .millisecondsSinceEpoch,
              endedAtMs: Value(endedAt.millisecondsSinceEpoch),
              status: 'finished',
              lastSeq: const Value(3),
              syncedSeq: Value(synced ? 3 : 1),
              ownerId: const Value('u1'),
              metaVersion: const Value(2),
              syncedMetaVersion: Value(metaSynced ? 2 : 1),
              journalDeleted: Value(journalDeleted),
            ),
          );
      await db.batch(
        (b) => b.insertAll(db.tripPoints, [
          for (final p in [_p(1), _p(2), _p(3)]) p.toCompanion(id),
        ]),
      );
    }

    test(
      'đã lên server xong + quá 7 ngày → xoá điểm, giữ dòng chuyến',
      () async {
        await seedTrip('old', endedAt: now.subtract(const Duration(days: 8)));
        build();
        await settle();

        expect(await seqs('old'), isEmpty);
        expect((await row('old'))!.lastSeq, 3);
      },
    );

    test('thiếu một điều kiện → giữ điểm', () async {
      final old = now.subtract(const Duration(days: 8));
      await seedTrip('recent', endedAt: now.subtract(const Duration(days: 6)));
      await seedTrip('unsynced', endedAt: old, synced: false);
      await seedTrip('meta', endedAt: old, metaSynced: false);
      await seedTrip('journal', endedAt: old, journalDeleted: false);
      build();
      await settle();

      for (final id in ['recent', 'unsynced', 'meta', 'journal']) {
        expect(await seqs(id), [1, 2, 3], reason: id);
      }
    });
  });

  group('chủ dữ liệu', () {
    /// Chuyến kết thúc, [pending] = còn điểm chưa gửi.
    Future<void> owned(
      String id,
      String? owner, {
      bool pending = true,
      bool journalDeleted = true,
    }) async {
      await db
          .into(db.tripRecords)
          .insert(
            TripRecordsCompanion.insert(
              id: id,
              startedAtMs: 0,
              endedAtMs: const Value(1),
              status: 'finished',
              lastSeq: const Value(2),
              syncedSeq: Value(pending ? 0 : 2),
              metaVersion: const Value(1),
              syncedMetaVersion: const Value(1),
              journalDeleted: Value(journalDeleted),
              ownerId: Value(owner),
            ),
          );
      for (final seq in [1, 2]) {
        await db.into(db.tripPoints).insert(_p(seq).toCompanion(id));
      }
    }

    test('chuyến mới mang chủ là người đang đăng nhập', () async {
      journal['t1'] = [_p(1)];
      build();
      nativeStatus(recording('t1'));
      await settle();

      expect((await row('t1'))!.ownerId, 'u1');
    });

    test('chưa đăng nhập (journal sót lúc mở app) → chưa có chủ', () async {
      journal['old'] = [_p(1)];
      user.id = null;
      build();
      await settle();

      expect((await row('old'))!.ownerId, isNull);
    });

    test('pendingUploads chỉ trả chuyến của người đang đăng nhập', () async {
      await owned('mine', 'u1');
      await owned('other', 'u2');
      await owned('none', null);
      await owned('done', 'u1', pending: false);
      build();
      await settle();

      expect((await repo.pendingUploads()).valueOrNull, ['mine']);
      user.id = null;
      expect((await repo.pendingUploads()).valueOrNull, isEmpty);
    });

    test(
      'uploadStep không gửi chuyến của người khác (đổi tài khoản giữa vòng)',
      () async {
        await owned('other', 'u2');
        build();
        await settle();

        expect((await repo.uploadStep('other')).valueOrNull, isFalse);
        verifyNever(() => api.putPoints(any(), any()));
      },
    );

    test(
      'claimUnowned gán chủ cho chuyến chưa có chủ, không đụng chuyến khác',
      () async {
        await owned('none', null);
        await owned('other', 'u2');
        build();
        await settle();

        expect((await repo.claimUnowned('u1')).valueOrNull, 1);
        expect((await row('none'))!.ownerId, 'u1');
        expect((await row('other'))!.ownerId, 'u2');
      },
    );

    test(
      'pendingCountByOwner đếm theo chủ, bỏ chuyến chưa có chủ / đã xong',
      () async {
        await owned('a1', 'u1');
        await owned('b1', 'u2');
        await owned('b2', 'u2');
        await owned('b3', 'u2', pending: false);
        await owned('none', null);
        build();
        await settle();

        expect((await repo.pendingCountByOwner()).valueOrNull, {
          'u1': 1,
          'u2': 2,
        });
      },
    );

    test(
      'discardPending xoá chuyến chưa gửi + điểm + journal, giữ chuyến đã gửi',
      () async {
        await owned('b1', 'u2', journalDeleted: false);
        journal['b1'] = [_p(1), _p(2)];
        await owned('b2', 'u2', pending: false);
        await owned('a1', 'u1');
        current = null;
        build();
        await settle();

        expect((await repo.discardPending('u2')).valueOrNull, 1);
        expect(await row('b1'), isNull);
        expect(await seqs('b1'), isEmpty);
        expect(journal.containsKey('b1'), isFalse);
        expect(await row('b2'), isNotNull);
        expect(await row('a1'), isNotNull);
      },
    );

    test('discardPending giữ chuyến đang ghi trên máy', () async {
      journal['t1'] = [_p(1)];
      build();
      nativeStatus(recording('t1'));
      await settle();

      expect((await repo.discardPending('u1')).valueOrNull, 0);
      expect(await row('t1'), isNotNull);
    });

    test('xoá journal lỗi → giữ hàng (không để journal nhập lại thành chuyến không chủ)', () async {
      await owned('b1', 'u2', journalDeleted: false);
      build();
      await settle();
      when(() => client.deleteTripJournal('b1'))
          .thenAnswer((_) async => throw PlatformException(code: 'IO'));

      expect((await repo.discardPending('u2')).valueOrNull, 0);
      expect(await row('b1'), isNotNull);
    });
  });
}
