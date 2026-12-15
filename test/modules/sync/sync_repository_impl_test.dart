import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/modules/sync/data/repositories/sync_repository_impl.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTripSync extends Mock implements TripSyncRepository;

class _MockEvidenceSync extends Mock implements EvidenceSyncRepository;

/// jitter = 0.8 + 0.5 * 0.4 = 1.0 → backoff đúng 2^n giây.
class _MidRandom implements Random {
  @override
  double nextDouble() => 0.5;

  @override
  bool nextBool() => false;

  @override
  int nextInt(int max) => 0;
}

void main() {
  late AppDatabase db;
  late _MockTripSync trips;
  late _MockEvidenceSync evidence;

  /// Số bước còn lại của mỗi file bằng chứng.
  late Map<String, int> evidenceSteps;

  /// Thứ tự gọi `uploadStep` của mọi nguồn: `trip:a`, `evidence:v`…
  late List<String> calls;
  late StreamController<List<ConnectivityResult>> network;
  late StreamController<void> changes;
  late DateTime now;
  late SyncRepositoryImpl sync;

  /// Số bước còn lại của mỗi chuyến; uploadStep trừ dần.
  late Map<String, int> steps;
  Failure? failWith;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    trips = _MockTripSync();
    evidence = _MockEvidenceSync();
    evidenceSteps = {};
    calls = [];
    network = StreamController.broadcast();
    changes = StreamController.broadcast();
    now = DateTime.utc(2026, 12, 9, 8);
    steps = {};
    failWith = null;

    when(() => trips.changes).thenAnswer((_) => changes.stream);
    when(() => evidence.changes).thenAnswer((_) => const Stream.empty());
    when(() => evidence.pendingIncidents())
        .thenAnswer((_) async => const Ok([]));
    when(() => evidence.pendingEvidence()).thenAnswer(
      (_) async => Ok([
        for (final e in evidenceSteps.entries)
          if (e.value > 0) e.key,
      ]),
    );
    when(() => evidence.uploadStep(any())).thenAnswer((inv) async {
      final id = inv.positionalArguments.first as String;
      calls.add('evidence:$id');
      evidenceSteps[id] = evidenceSteps[id]! - 1;
      return Ok(evidenceSteps[id]! > 0);
    });
    when(() => trips.pendingUploads()).thenAnswer(
      (_) async => Ok([
        for (final e in steps.entries)
          if (e.value > 0) e.key,
      ]),
    );
    when(() => trips.uploadStep(any())).thenAnswer((inv) async {
      final failure = failWith;
      if (failure != null) return Err(failure);
      final id = inv.positionalArguments.first as String;
      calls.add('trip:$id');
      steps[id] = steps[id]! - 1;
      return Ok(steps[id]! > 0);
    });

    sync = SyncRepositoryImpl.withOptions(
      db,
      trips,
      evidence,
      network.stream,
      now: () => now,
      random: _MidRandom(),
    );
  });

  tearDown(() async {
    await sync.dispose();
    await network.close();
    await changes.close();
    await db.close();
  });

  Future<SyncJobRow?> job(String key) => (db.select(
    db.syncJobs,
  )..where((j) => j.key.equals(key))).getSingleOrNull();

  test('gửi hết từng bước; xong thì pending = 0', () async {
    steps = {'a': 3, 'b': 1};

    await sync.syncNow();

    verify(() => trips.uploadStep('a')).called(3);
    verify(() => trips.uploadStep('b')).called(1);
    expect(await sync.watchStatus().first, SyncStatus(lastSyncedAt: now));
  });

  group('running (chip "Đang đồng bộ")', () {
    Future<List<bool>> runningDuring(Future<void> Function() action) async {
      final seen = <bool>[];
      final sub = sync.watchStatus().listen((s) => seen.add(s.running));
      await action();
      await pumpEventQueue();
      await sub.cancel();
      return seen;
    }

    test('có việc gửi → bật trong lúc gửi, tắt khi xong', () async {
      steps = {'a': 2};

      final seen = await runningDuring(sync.syncNow);

      expect(seen, [false, true, false]);
    });

    test('không có gì để gửi → không bật (không nhấp nháy)', () async {
      final seen = await runningDuring(sync.syncNow);

      expect(seen, isNot(contains(true)));
    });

    test('đang chờ backoff chung → không bật', () async {
      steps = {'a': 1};
      failWith = const NoInternetFailure();
      await sync.syncNow();

      final seen = await runningDuring(sync.syncNow);

      expect(seen, isNot(contains(true)));
    });
  });

  test('lỗi → status có giờ thử lại; lượt sau ổn → có giờ lần cuối', () async {
    steps = {'a': 1};
    failWith = const ServerFailure(500);
    await sync.syncNow();

    var status = await sync.watchStatus().first;
    expect(status.pending, 1);
    expect(status.nextAttemptAt, now.add(const Duration(seconds: 2)));
    expect(status.lastSyncedAt, isNull);

    failWith = null;
    now = now.add(const Duration(seconds: 3));
    await sync.syncNow();
    status = await sync.watchStatus().first;
    expect(status.pending, 0);
    expect(status.nextAttemptAt, isNull);
    expect(status.lastSyncedAt, now);
  });

  test('lỗi 5xx của một mục → sổ riêng mục đó, mục khác vẫn gửi', () async {
    steps = {'a': 1, 'b': 1};
    when(() => trips.uploadStep('a'))
        .thenAnswer((_) async => const Err(ServerFailure(500)));

    await sync.syncNow();

    final j = (await job('trip:a'))!;
    expect(j.attempts, 1);
    expect(j.failed, isFalse);
    expect(
      j.nextAttemptAtMs,
      now.add(const Duration(seconds: 2)).millisecondsSinceEpoch,
    );
    expect(steps['b'], 0);
    expect(await job(SyncRepositoryImpl.globalKey), isNull);
  });

  test('lỗi riêng: chưa tới hạn thì bỏ qua, tới hạn thì gửi lại', () async {
    steps = {'a': 1};
    failWith = const ServerFailure(503);
    await sync.syncNow();

    failWith = null;
    await sync.syncNow(); // chưa tới hạn
    verify(() => trips.uploadStep('a')).called(1);

    now = now.add(const Duration(seconds: 3));
    await sync.syncNow();
    verify(() => trips.uploadStep('a')).called(1);
    expect(await job('trip:a'), isNull); // xong → xoá sổ
  });

  group('lỗi chung (mất mạng, timeout, 401)', () {
    test('server chết, 3 mục chờ → chỉ 1 request, một backoff chung', () async {
      steps = {'a': 1, 'b': 1, 'c': 1};
      failWith = const NoInternetFailure();

      await sync.syncNow();

      verify(() => trips.uploadStep(any())).called(1);
      final g = (await job(SyncRepositoryImpl.globalKey))!;
      expect(g.attempts, 1);
      expect(g.failed, isFalse);
      expect(await job('trip:a'), isNull);
      expect(
        (await sync.watchStatus().first).lastFailure,
        isA<NoInternetFailure>(),
      );
    });

    test('đang chờ backoff chung → không gọi gì', () async {
      steps = {'a': 1, 'b': 1};
      failWith = const TimeoutFailure();
      await sync.syncNow();
      clearInteractions(trips);

      await sync.syncNow();

      verifyNever(() => trips.uploadStep(any()));
    });

    test('tới hạn, mạng ổn → gửi hết, xoá sổ chung', () async {
      steps = {'a': 1, 'b': 1};
      failWith = const NoInternetFailure();
      await sync.syncNow();

      failWith = null;
      now = now.add(const Duration(seconds: 3));
      await sync.syncNow();

      expect(steps.values, everyElement(0));
      expect(await job(SyncRepositoryImpl.globalKey), isNull);
    });

    test('backoff chung tăng dần qua các lượt', () async {
      steps = {'a': 1, 'b': 1};
      failWith = const NoInternetFailure();
      await sync.syncNow();
      now = now.add(const Duration(seconds: 3));
      await sync.syncNow();

      final g = (await job(SyncRepositoryImpl.globalKey))!;
      expect(g.attempts, 2);
      expect(
        g.nextAttemptAtMs,
        now.add(const Duration(seconds: 4)).millisecondsSinceEpoch,
      );
    });

    test('401 (chờ đăng nhập lại) là lỗi chung, không failed', () async {
      steps = {'a': 1};
      failWith = const UnauthorizedFailure();

      await sync.syncNow();

      expect((await job(SyncRepositoryImpl.globalKey))!.failed, isFalse);
    });
  });

  test(
    'lỗi 4xx → failed, không tự thử lại kể cả force; retryFailed thì thử',
    () async {
      steps = {'a': 1};
      failWith = const RequestFailure(400);

      await sync.syncNow();
      expect((await job('trip:a'))!.failed, isTrue);
      expect((await sync.watchStatus().first).failed, 1);

      failWith = null;
      await sync.syncNow(force: true);
      verify(() => trips.uploadStep('a')).called(1);

      await sync.retryFailed();
      verify(() => trips.uploadStep('a')).called(1);
      expect((await sync.watchStatus().first).pending, 0);
    },
  );

  test('mạng có lại → bỏ thời gian chờ, gửi ngay', () async {
    steps = {'a': 1};
    failWith = const TimeoutFailure();
    sync.start();
    await pumpEventQueue();
    clearInteractions(trips);

    failWith = null;
    network.add([ConnectivityResult.wifi]);
    await pumpEventQueue();
    await sync.syncNow();

    verify(() => trips.uploadStep('a')).called(1);
    expect(steps['a'], 0);
  });

  test('mất mạng (none) không kích hoạt', () async {
    sync.start();
    await pumpEventQueue();
    clearInteractions(trips);

    network.add([ConnectivityResult.none]);
    await pumpEventQueue();

    verifyNever(() => trips.pendingUploads());
  });

  test('có dữ liệu mới → chạy một lượt', () async {
    sync.start();
    await pumpEventQueue();
    steps = {'a': 1};

    changes.add(null);
    await pumpEventQueue();
    await sync.syncNow();

    expect(steps['a'], 0);
  });

  group('nhiều nguồn', () {
    test('bằng chứng gửi tối đa 8 bước rồi nhường chuyến đi', () async {
      evidenceSteps = {'v': 20};
      // Điểm GPS mới tới khi video đang tải dở (bước thứ 3).
      when(() => evidence.uploadStep(any())).thenAnswer((inv) async {
        final id = inv.positionalArguments.first as String;
        calls.add('evidence:$id');
        evidenceSteps[id] = evidenceSteps[id]! - 1;
        if (evidenceSteps[id] == 17) steps = {'a': 1};
        return Ok(evidenceSteps[id]! > 0);
      });

      await sync.syncNow();

      final trip = calls.indexOf('trip:a');
      final evidenceCalls = calls.where((c) => c == 'evidence:v').length;
      expect(evidenceCalls, 20);
      // 8 bước video → lượt mới bắt đầu từ chuyến → điểm GPS lên trước phần
      // còn lại của video.
      expect(trip, 8);
      expect(await sync.watchStatus().first, SyncStatus(lastSyncedAt: now));
    });

    test(
      'pending đếm cả file bằng chứng; lỗi riêng ghi khoá evidence:<id>',
      () async {
        evidenceSteps = {'v': 2};
        when(() => evidence.uploadStep(any()))
            .thenAnswer((_) async => const Err(ServerFailure(500)));

        await sync.syncNow();

        expect((await sync.watchStatus().first).pending, 1);
        expect((await job('evidence:v'))?.attempts, 1);
      },
    );

    test('mất mạng ở bước bằng chứng → dừng cả lượt, backoff chung', () async {
      evidenceSteps = {'v': 2, 'w': 2};
      when(() => evidence.uploadStep(any()))
          .thenAnswer((_) async => const Err(NoInternetFailure()));

      await sync.syncNow();

      verify(() => evidence.uploadStep(any())).called(1);
      expect(await job(SyncRepositoryImpl.globalKey), isNotNull);
    });
  });

  test('backoff 2^n giây, tối đa 5 phút', () {
    expect(sync.backoff(1), const Duration(seconds: 2));
    expect(sync.backoff(4), const Duration(seconds: 16));
    expect(sync.backoff(30), const Duration(minutes: 5));
  });

  group('chủ dữ liệu', () {
    test('claimUnowned nhận cả chuyến và sự cố, trả tổng', () async {
      when(() => trips.claimUnowned('u1')).thenAnswer((_) async => const Ok(2));
      when(() => evidence.claimUnowned('u1'))
          .thenAnswer((_) async => const Ok(1));

      expect((await sync.claimUnowned('u1')).valueOrNull, 3);
    });

    test('claimUnowned: chuyến lỗi → Err, không nhận sự cố', () async {
      when(() => trips.claimUnowned('u1'))
          .thenAnswer((_) async => const Err(StorageFailure()));

      expect(
        (await sync.claimUnowned('u1')).failureOrNull,
        isA<StorageFailure>(),
      );
      verifyNever(() => evidence.claimUnowned(any()));
    });

    test('pendingByOwner gộp hai nguồn theo chủ', () async {
      when(() => trips.pendingCountByOwner())
          .thenAnswer((_) async => const Ok({'u1': 2, 'u2': 1}));
      when(() => evidence.pendingCountByOwner())
          .thenAnswer((_) async => const Ok({'u2': 3, 'u3': 1}));

      final owners = (await sync.pendingByOwner()).valueOrNull!;
      expect(
        owners,
        unorderedEquals(const [
          PendingOwner(ownerId: 'u1', trips: 2),
          PendingOwner(ownerId: 'u2', trips: 1, incidents: 3),
          PendingOwner(ownerId: 'u3', incidents: 1),
        ]),
      );
      expect(owners.firstWhere((o) => o.ownerId == 'u2').total, 4);
    });

    test('discardOwner xoá cả hai nguồn của chủ đó', () async {
      when(() => trips.discardPending('u2'))
          .thenAnswer((_) async => const Ok(1));
      when(() => evidence.discardPending('u2'))
          .thenAnswer((_) async => const Ok(2));

      expect(await sync.discardOwner('u2'), const Ok(unit));
      verify(() => trips.discardPending('u2')).called(1);
      verify(() => evidence.discardPending('u2')).called(1);
    });
  });
}
