import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/modules/sync/domain/entities/pending_owner.dart';
import 'package:fleet_companion/modules/sync/domain/entities/sync_status.dart';
import 'package:fleet_companion/modules/sync/domain/repositories/sync_repository.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Bộ đồng bộ: mỗi lúc chỉ một lượt; mỗi mục gửi từng bước tới hết hoặc tới
/// lỗi đầu tiên.
///
/// - Lỗi tạm (`isRetryable`, 401 – chờ đăng nhập lại): thử lại sau
///   `min(2^attempts, 300)` giây ± 20% (nhiều máy không dội server cùng lúc).
/// - Lỗi 4xx khác: `failed`, không tự thử lại (gửi lại y hệt cũng vô ích).
/// - Mạng có lại → bỏ thời gian chờ, chạy ngay.
///
/// Gửi lại an toàn vì mọi bước đều idempotent ở phía nguồn dữ liệu.
///
/// Nhiều nguồn ([_sources]), gửi theo thứ tự chuyến → sự cố → bằng chứng.
/// Bằng chứng chỉ được [evidenceStepsPerPass] bước mỗi lượt rồi nhường: video
/// 500 MB không giữ lượt cả chục phút trong khi điểm GPS mới phải chờ.
@LazySingleton(as: SyncRepository)
class SyncRepositoryImpl implements SyncRepository {
  SyncRepositoryImpl(
    AppDatabase db,
    TripSyncRepository trips,
    EvidenceSyncRepository evidence,
    Connectivity connectivity,
  ) : this.withOptions(db, trips, evidence, connectivity.onConnectivityChanged);

  @visibleForTesting
  SyncRepositoryImpl.withOptions(
    this._db,
    this._trips,
    this._evidence,
    this._connectivity, {
    DateTime Function()? now,
    Random? random,
  }) : _now = now ?? DateTime.now,
       _random = random ?? Random();

  final AppDatabase _db;
  final TripSyncRepository _trips;
  final EvidenceSyncRepository _evidence;
  final Stream<List<ConnectivityResult>> _connectivity;
  final DateTime Function() _now;
  final Random _random;

  static const maxBackoff = Duration(minutes: 5);

  /// Số bước (≈ chunk 1 MB) một file bằng chứng được gửi trong một lượt.
  static const evidenceStepsPerPass = 8;

  /// Một loại dữ liệu cần gửi. Khoá `sync_jobs` = `<prefix>:<id>`.
  late final List<_Source> _sources = [
    (
      prefix: 'trip',
      pending: _trips.pendingUploads,
      step: _trips.uploadStep,
      maxSteps: null,
    ),
    (
      prefix: 'incident',
      pending: _evidence.pendingIncidents,
      step: _evidence.uploadIncident,
      maxSteps: null,
    ),
    (
      prefix: 'evidence',
      pending: _evidence.pendingEvidence,
      step: _evidence.uploadStep,
      maxSteps: evidenceStepsPerPass,
    ),
  ];

  final _statusController = StreamController<SyncStatus>.broadcast();
  SyncStatus _status = const SyncStatus();
  final _subs = <StreamSubscription<void>>[];
  Timer? _retryTimer;
  Future<void>? _running;
  bool _again = false;
  bool _started = false;

  @override
  Stream<SyncStatus> watchStatus() => Stream.multi((controller) {
    controller.add(_status);
    final sub = _statusController.stream.listen(
      controller.add,
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.onCancel = sub.cancel;
  });

  @override
  void start() {
    if (_started) return;
    _started = true;
    _subs
      ..add(
        _connectivity.listen((results) {
          if (results.any((r) => r != ConnectivityResult.none)) {
            unawaited(syncNow(force: true));
          }
        }),
      )
      ..add(_trips.changes.listen((_) => unawaited(syncNow())))
      ..add(_evidence.changes.listen((_) => unawaited(syncNow())));
    unawaited(syncNow());
  }

  @override
  Future<void> syncNow({bool force = false}) async {
    if (force) {
      await guardDatabase(
        () => (_db.update(_db.syncJobs)..where((j) => j.failed.equals(false)))
            .write(const SyncJobsCompanion(nextAttemptAtMs: Value(0))),
      );
    }
    final running = _running;
    if (running != null) {
      _again = true; // đang chạy → chạy thêm một lượt sau khi xong
      return await running;
    }
    final run = _loop();
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
  }

  @override
  Future<void> retryFailed() async {
    await guardDatabase(
      () =>
          (_db.update(_db.syncJobs)..where((j) => j.failed.equals(true))).write(
            const SyncJobsCompanion(
              failed: Value(false),
              attempts: Value(0),
              nextAttemptAtMs: Value(0),
            ),
          ),
    );
    await syncNow();
  }

  @override
  Future<Result<int>> claimUnowned(String userId) async {
    final trips = await _trips.claimUnowned(userId);
    if (trips case Err(:final failure)) return Err(failure);
    final incidents = await _evidence.claimUnowned(userId);
    if (incidents case Err(:final failure)) return Err(failure);
    return Ok(trips.valueOrNull! + incidents.valueOrNull!);
  }

  @override
  Future<Result<List<PendingOwner>>> pendingByOwner() async {
    final trips = await _trips.pendingCountByOwner();
    if (trips case Err(:final failure)) return Err(failure);
    final incidents = await _evidence.pendingCountByOwner();
    if (incidents case Err(:final failure)) return Err(failure);
    final t = trips.valueOrNull!;
    final i = incidents.valueOrNull!;
    return Ok([
      for (final owner in {...t.keys, ...i.keys})
        PendingOwner(
          ownerId: owner,
          trips: t[owner] ?? 0,
          incidents: i[owner] ?? 0,
        ),
    ]);
  }

  @override
  Future<Result<Unit>> discardOwner(String ownerId) async {
    final trips = await _trips.discardPending(ownerId);
    if (trips case Err(:final failure)) return Err(failure);
    final incidents = await _evidence.discardPending(ownerId);
    if (incidents case Err(:final failure)) return Err(failure);
    return const Ok(unit);
  }

  Future<void> _loop() async {
    // KHÔNG bật `running` ở đây: lượt chạy rất thường xuyên (mỗi lần nhập điểm
    // ~30 s, mỗi lần đổi mạng) mà phần lớn không có gì để gửi / đang chờ backoff
    // → chip "Đang đồng bộ" nhấp nháy liên tục. Chỉ bật khi gọi server ([_drain]).
    Failure? lastFailure;
    do {
      _again = false;
      final result = await guardDatabase(_pass);
      lastFailure = switch (result) {
        Ok(:final value) => value,
        Err(:final failure) => failure,
      };
    } while (_again);
    final summary = await guardDatabase(_summary);
    final next = await _scheduleRetry();
    _emit(
      (summary.valueOrNull ?? _status).copyWith(
        running: false,
        lastFailure: lastFailure,
        nextAttemptAt: next,
        lastSyncedAt: lastFailure == null ? _now() : _status.lastSyncedAt,
      ),
    );
  }

  /// Sổ chung cho lỗi không thuộc riêng mục nào (xem [isGlobalFailure]).
  static const globalKey = 'global';

  /// Mất mạng, timeout, 401: mục đầu tiên gặp thì mục sau chắc chắn cũng gặp
  /// → dừng cả lượt, **một** backoff chung. Không thì N mục chờ = N request mỗi
  /// chu kỳ (server chết mà app vẫn gọi dồn dập).
  @visibleForTesting
  static bool isGlobalFailure(Failure f) =>
      f is NoInternetFailure || f is TimeoutFailure || f is UnauthorizedFailure;

  /// Lỗi chung gần nhất – để báo trong lúc chờ backoff chung (chỉ trong RAM).
  Failure? _lastGlobalFailure;

  /// Một lượt qua mọi mục đang chờ. Trả lỗi gần nhất (nếu có).
  Future<Failure?> _pass() async {
    var global = await _job(globalKey);
    final now = _now().millisecondsSinceEpoch;
    if (global != null && global.nextAttemptAtMs > now) {
      return _lastGlobalFailure; // đang chờ mạng / đăng nhập: không gọi gì
    }
    Failure? lastFailure;
    for (final source in _sources) {
      final pending = await source.pending();
      if (pending case Err(:final failure)) return failure;
      for (final id in pending.valueOrNull!) {
        final key = '${source.prefix}:$id';
        final job = await _job(key);
        if (job != null && (job.failed || job.nextAttemptAtMs > now)) continue;
        final (failure, progressed) = await _drain(
          key,
          job,
          global,
          () => source.step(id),
          maxSteps: source.maxSteps,
        );
        if (progressed) global = null; // _drain đã xoá sổ chung
        if (failure != null && isGlobalFailure(failure)) {
          _lastGlobalFailure = failure;
          return failure;
        }
        lastFailure = failure ?? lastFailure;
      }
    }
    return lastFailure;
  }

  /// Gửi từng bước tới khi hết việc, gặp lỗi, hoặc đủ [maxSteps] (còn việc →
  /// `_again`: lượt sau làm tiếp, sau khi các nguồn trước đã được gửi).
  /// Trả (lỗi, đã có bước thành công). Bước thành công → xoá sổ của mục và sổ
  /// chung (mạng đã ổn).
  Future<(Failure?, bool)> _drain(
    String key,
    SyncJobRow? job,
    SyncJobRow? global,
    Future<Result<bool>> Function() step, {
    int? maxSteps,
  }) async {
    var current = job;
    var globalRow = global;
    var progressed = false;
    var steps = 0;
    _emit(_status.copyWith(running: true));
    while (true) {
      switch (await step()) {
        case Ok(value: final more):
          progressed = true;
          final done = [?current?.key, ?globalRow?.key];
          if (done.isNotEmpty) {
            await (_db.delete(
              _db.syncJobs,
            )..where((j) => j.key.isIn(done))).go();
            current = null;
            globalRow = null;
            _lastGlobalFailure = null;
          }
          if (!more) return (null, progressed);
          if (maxSteps != null && ++steps >= maxSteps) {
            _again = true;
            return (null, progressed);
          }
        case Err(:final failure):
          if (isGlobalFailure(failure)) {
            await _recordFailure(globalKey, globalRow, failure);
          } else {
            await _recordFailure(key, current, failure);
          }
          return (failure, progressed);
      }
    }
  }

  Future<void> _recordFailure(
    String key,
    SyncJobRow? job,
    Failure failure,
  ) async {
    final attempts = (job?.attempts ?? 0) + 1;
    final retry = failure.isRetryable || isGlobalFailure(failure);
    await _db
        .into(_db.syncJobs)
        .insertOnConflictUpdate(
          SyncJobsCompanion.insert(
            key: key,
            attempts: Value(attempts),
            nextAttemptAtMs: Value(
              _now().add(backoff(attempts)).millisecondsSinceEpoch,
            ),
            lastError: Value('$failure'),
            failed: Value(!retry),
          ),
        );
  }

  /// `2^attempts` giây (lần 1 = 2 s), tối đa [maxBackoff], ± 20%.
  @visibleForTesting
  Duration backoff(int attempts) {
    final base = min(
      pow(2, min(attempts, 20)).toInt() * 1000,
      maxBackoff.inMilliseconds,
    );
    final jitter = 0.8 + _random.nextDouble() * 0.4;
    return Duration(milliseconds: (base * jitter).round());
  }

  Future<SyncJobRow?> _job(String key) => (_db.select(
    _db.syncJobs,
  )..where((j) => j.key.equals(key))).getSingleOrNull();

  Future<SyncStatus> _summary() async {
    final keys = {
      for (final source in _sources)
        for (final id in (await source.pending()).valueOrNull ?? const [])
          '${source.prefix}:$id',
    };
    final jobs = await _db.select(_db.syncJobs).get();
    // Mục đã xong thì bỏ sổ thử lại cũ (giữ sổ chung nếu còn mục chờ).
    final stale = [
      for (final j in jobs)
        if (!keys.contains(j.key) && (j.key != globalKey || keys.isEmpty))
          j.key,
    ];
    if (stale.isNotEmpty) {
      await (_db.delete(_db.syncJobs)..where((j) => j.key.isIn(stale))).go();
    }
    return _status.copyWith(
      pending: keys.length,
      failed: jobs.where((j) => j.failed && keys.contains(j.key)).length,
    );
  }

  /// Hẹn lượt sau ở thời điểm thử lại sớm nhất. Trả thời điểm đó (để UI hiện).
  Future<DateTime?> _scheduleRetry() async {
    _retryTimer?.cancel();
    final jobs = await guardDatabase(
      () => (_db.select(
        _db.syncJobs,
      )..where((j) => j.failed.equals(false))).get(),
    );
    final next = jobs.valueOrNull
        ?.map((j) => j.nextAttemptAtMs)
        .fold<int?>(null, (a, b) => a == null ? b : min(a, b));
    if (next == null) return null;
    final wait = Duration(
      milliseconds: max(0, next - _now().millisecondsSinceEpoch),
    );
    _retryTimer = Timer(wait, () => unawaited(syncNow()));
    return DateTime.fromMillisecondsSinceEpoch(next, isUtc: true);
  }

  void _emit(SyncStatus status) {
    if (status == _status) return;
    _status = status;
    _statusController.add(status);
  }

  /// Singleton sống cả app nên app không gọi; test gọi để dọn.
  @visibleForTesting
  Future<void> dispose() async {
    _retryTimer?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    await _running;
    await _statusController.close();
  }
}

/// Một nguồn dữ liệu cần gửi. `maxSteps` `null` = gửi tới hết.
typedef _Source = ({
  String prefix,
  Future<Result<List<String>>> Function() pending,
  Future<Result<bool>> Function(String id) step,
  int? maxSteps,
});
