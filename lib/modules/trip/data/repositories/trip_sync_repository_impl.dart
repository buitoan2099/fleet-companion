import 'dart:async';

import 'package:drift/drift.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/trip/data/mappers/trip_row_mappers.dart';
import 'package:fleet_companion/modules/trip/data/sources/remote/trip_remote_source.dart';
import 'package:fleet_companion/modules/trip/domain/entities/track_metrics.dart';
import 'package:fleet_companion/modules/trip/domain/entities/trip_status.dart';
import 'package:fleet_companion/modules/trip/domain/repositories/trip_repository.dart';
import 'package:fleet_companion/modules/trip/domain/repositories/trip_sync_repository.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:fleet_companion/shared/session/contracts/current_user.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:vehicle_link/vehicle_link.dart' as link;

/// Journal native → Drift → server.
///
/// - **Nhập**: theo `seq`, `insertOrIgnore` trên khoá `(tripId, seq)` → nhập lại
///   không trùng. Đang ghi → định kỳ [importEvery]; kết thúc → nhập hết rồi xoá
///   journal; mở app → dọn journal / dòng sót (chuyến kết thúc khi app tắt)
///   và xoá điểm của chuyến đã lên server xong quá [keepPointsFor].
/// - **Gửi**: thông tin chuyến trước (server cần có chuyến), rồi lô điểm
///   `seq > syncedSeq`; server trả `ackSeq` → `syncedSeq = ackSeq`.
///
/// Mỗi chuyến có chủ (`ownerId`, người đăng nhập lúc tạo hàng): chỉ gửi chuyến
/// của người đang đăng nhập – token của người này không được ghi dữ liệu của
/// người khác lên server.
///
/// Mọi việc nhập chạy tuần tự trong một hàng ([_enqueue]) để trạng thái chuyến
/// và lần nhập định kỳ không chen nhau.
@LazySingleton(as: TripSyncRepository)
class TripSyncRepositoryImpl implements TripSyncRepository {
  TripSyncRepositoryImpl(
    AppDatabase db,
    TripRepository trips,
    link.VehicleLinkClient client,
    TripRemoteSource api,
    CurrentUser user,
  ) : this.withOptions(db, trips, client, api, user);

  @visibleForTesting
  TripSyncRepositoryImpl.withOptions(
    this._db,
    this._trips,
    this._client,
    this._remote,
    this._user, {
    DateTime Function()? now,
    this.importEvery = const Duration(seconds: 30),
    this.batchSize = 500,
    this.keepPointsFor = const Duration(days: 7),
  }) : _now = now ?? DateTime.now {
    _statusSub = _trips.watchStatus().listen(
      (s) => _enqueue(() => _onStatus(s)),
    );
    _enqueue(_reconcile);
  }

  final AppDatabase _db;
  final TripRepository _trips;
  final link.VehicleLinkClient _client;
  final TripRemoteSource _remote;
  final CurrentUser _user;
  final DateTime Function() _now;

  /// Chu kỳ nhập khi đang ghi: chuyến dài lên server dần, journal không phình.
  final Duration importEvery;

  /// Số điểm mỗi request gửi server.
  final int batchSize;

  /// Giữ điểm của chuyến đã lên server xong bao lâu (tính từ lúc kết thúc).
  /// Quá hạn → xoá điểm, giữ dòng `trips` (tóm tắt); cần xem lại thì tải từ
  /// server (`GET /trips/<id>/points`).
  final Duration keepPointsFor;

  static const _readPage = 1000;

  late final StreamSubscription<TripStatus?> _statusSub;
  final _changes = StreamController<void>.broadcast();
  Timer? _importTimer;

  /// Chuyến đang theo dõi (đang ghi / gián đoạn chưa kết thúc).
  String? _activeId;
  Future<void> _queue = Future.value();

  @override
  Stream<void> get changes => _changes.stream;

  // ---------------------------------------------------------------------------
  // Nhập journal
  // ---------------------------------------------------------------------------

  /// Việc nền: lỗi chỉ ghi log – lần kích hoạt sau (định kỳ, đổi trạng thái,
  /// mở app) làm lại từ `lastSeq` trong DB, không mất gì.
  void _enqueue(Future<void> Function() task) {
    _queue = _queue.then((_) async {
      final result = await guardDatabase(task);
      if (result case Err(:final failure)) {
        debugPrint('TripSync: $failure');
      }
    });
  }

  /// Như [_enqueue] nhưng trả kết quả cho người gọi (việc người dùng bấm).
  Future<Result<T>> _run<T>(Future<T> Function() task) {
    final done = Completer<Result<T>>();
    _queue = _queue.then((_) async => done.complete(await guardDatabase(task)));
    return done.future;
  }

  /// Chờ hết việc đang xếp hàng (test).
  @visibleForTesting
  Future<void> idle() => _queue;

  Future<void> _onStatus(TripStatus? status) async {
    switch (status) {
      case null:
        final ended = _activeId;
        _activeId = null;
        _stopTimer();
        if (ended != null) await _finish(ended);
      case TripRecording(:final id, :final startedAt, :final paused):
        await _switchTo(id, startedAt);
        await _markResumed(id);
        await _setPaused(id, paused);
        await _import(id);
        _importTimer ??= Timer.periodic(importEvery, (_) {
          final id = _activeId;
          if (id != null) _enqueue(() => _import(id));
        });
      case TripInterrupted(
        :final id,
        :final startedAt,
        :final reason,
        :final paused,
        :final interruptedAt,
      ):
        await _switchTo(id, startedAt);
        _stopTimer();
        await _import(id);
        await _setMeta(
          id,
          status: 'interrupted',
          interruptReason: reason.name,
          // Kết thúc luôn khi đang gián đoạn → chuyến dừng ở giờ này.
          endedAtMs: interruptedAt?.millisecondsSinceEpoch,
          pausedMs: paused.inMilliseconds,
        );
    }
  }

  /// Chuyến cũ chưa được báo kết thúc mà đã sang chuyến khác → kết thúc nó.
  Future<void> _switchTo(String id, DateTime startedAt) async {
    final previous = _activeId;
    if (previous != null && previous != id) await _finish(previous);
    _activeId = id;
    await _ensureTrip(id, startedAt);
  }

  /// Chuyến gián đoạn được ghi tiếp → về `recording` (bỏ giờ dừng ghi), tăng
  /// `metaVersion` để server biết. Không gián đoạn trước đó → không đổi gì
  /// (không gửi thừa).
  Future<void> _markResumed(String id) async {
    final changed = await _db.customUpdate(
      'UPDATE trips SET status = ?, interrupt_reason = NULL, '
      'ended_at_ms = NULL, '
      'meta_version = meta_version + 1 WHERE id = ? AND status = ?',
      variables: [
        Variable.withString('recording'),
        Variable.withString(id),
        Variable.withString('interrupted'),
      ],
      updates: {_db.tripRecords},
    );
    if (changed > 0) _changes.add(null);
  }

  /// Thời gian dừng đổi (ghi tiếp sau gián đoạn, hoặc Android tự chạy lại
  /// service sau khi bị kill) → lưu + tăng `metaVersion`. Không đổi → bỏ qua.
  Future<void> _setPaused(String id, Duration paused) async {
    final ms = paused.inMilliseconds;
    final changed = await _db.customUpdate(
      'UPDATE trips SET paused_ms = ?, meta_version = meta_version + 1 '
      'WHERE id = ? AND paused_ms <> ?',
      variables: [
        Variable.withInt(ms),
        Variable.withString(id),
        Variable.withInt(ms),
      ],
      updates: {_db.tripRecords},
    );
    if (changed > 0) _changes.add(null);
  }

  void _stopTimer() {
    _importTimer?.cancel();
    _importTimer = null;
  }

  /// Mở app: chuyến có thể đã kết thúc khi app tắt (Android: nút Dừng trên
  /// thông báo), hoặc journal còn sót do app chết trước khi kịp xoá.
  Future<void> _reconcile() async {
    final current = await _trips.refresh();
    if (current.isErr) return; // không biết chuyến nào đang ghi → để lần sau
    final currentId = current.valueOrNull?.id;

    final journals = await guardNative(_client.listTripJournals);
    for (final id in journals.valueOrNull ?? const <String>[]) {
      if (id != currentId) await _finish(id);
    }
    final open = await (_db.select(
      _db.tripRecords,
    )..where((t) => t.status.isNotValue('finished'))).get();
    for (final row in open) {
      if (row.id != currentId) await _finish(row.id);
    }
    await _prunePoints();
  }

  /// Xoá điểm của chuyến đã xong hẳn: kết thúc, journal đã xoá (không nhập lại
  /// được nữa), server đã có đủ điểm và bản thông tin mới nhất, kết thúc trước
  /// [keepPointsFor]. Thiếu một điều kiện → giữ, vì điểm trong DB là bản duy
  /// nhất trên máy chưa chắc đã lên server.
  Future<void> _prunePoints() async {
    final before = _now().subtract(keepPointsFor).millisecondsSinceEpoch;
    final removed = await _db.customUpdate(
      'DELETE FROM track_points WHERE trip_id IN ( '
      'SELECT id FROM trips WHERE status = ? AND journal_deleted = 1 '
      'AND synced_seq = last_seq AND synced_meta_version = meta_version '
      'AND ended_at_ms IS NOT NULL AND ended_at_ms < ?)',
      variables: [Variable.withString('finished'), Variable.withInt(before)],
      updates: {_db.tripPoints},
      updateKind: UpdateKind.delete,
    );
    if (removed > 0) debugPrint('TripSync: đã dọn $removed điểm cũ');
  }

  /// Nhập hết, đánh dấu `finished`, rồi xoá journal.
  Future<void> _finish(String id) async {
    if (await _row(id) == null) {
      // Journal sót mà DB chưa có chuyến (app chết ngay sau startTrip):
      // giờ bắt đầu lấy từ điểm đầu tiên.
      final first = await _trips.readPoints(id, limit: 1);
      final startedAt = switch (first) {
        Ok(value: [final p, ...]) => p.recordedAt,
        _ => _now(),
      };
      await _ensureTrip(id, startedAt);
    }
    // Đọc journal lỗi → giữ journal, lần sau thử lại.
    if (!await _import(id)) return;

    final row = (await _row(id))!;
    if (row.status != 'finished') {
      final points =
          await (_db.select(_db.tripPoints)
                ..where((p) => p.tripId.equals(id))
                ..orderBy([(p) => OrderingTerm(expression: p.seq)]))
              .get();
      final metrics = TrackMetrics.of([for (final p in points) p.toEntity()]);
      await _setMeta(
        id,
        status: 'finished',
        // Kết thúc khi đang gián đoạn → giờ dừng ghi, không phải bây giờ (thời
        // gian từ lúc app bị tắt tới lúc bấm Kết thúc không phải thời gian chạy).
        endedAtMs: row.status == 'interrupted' && row.endedAtMs != null
            ? row.endedAtMs
            : _now().millisecondsSinceEpoch,
        distanceM: metrics.distanceM,
      );
    }
    if (!row.journalDeleted) {
      final deleted = await guardNative(() => _client.deleteTripJournal(id));
      if (deleted is Ok) {
        await (_db.update(_db.tripRecords)..where((t) => t.id.equals(id)))
            .write(const TripRecordsCompanion(journalDeleted: Value(true)));
      }
    }
  }

  /// Chủ = người đang đăng nhập. Mở app chưa khôi phục phiên (journal sót
  /// nhập ở [_reconcile]) → `null`, người đăng nhập kế tiếp nhận.
  Future<void> _ensureTrip(String id, DateTime startedAt) => _db
      .into(_db.tripRecords)
      .insert(
        TripRecordsCompanion.insert(
          id: id,
          startedAtMs: startedAt.millisecondsSinceEpoch,
          status: 'recording',
          ownerId: Value(_user.id),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  /// Đọc journal sau `lastSeq` trong DB, từng trang, mỗi trang một transaction
  /// (điểm + `lastSeq` cùng lúc). `false` = đọc journal lỗi.
  Future<bool> _import(String id) async {
    final row = await _row(id);
    if (row == null || row.journalDeleted) return true;
    var after = row.lastSeq;
    var imported = false;
    while (true) {
      // Trang mặc định của readPoints = [_readPage].
      final result = await _trips.readPoints(id, afterSeq: after);
      if (result case Err(:final failure)) {
        debugPrint('TripSync: đọc journal $id lỗi: $failure');
        return false;
      }
      final points = result.valueOrNull!;
      if (points.isEmpty) break;
      final last = points.last.seq;
      await _db.transaction(() async {
        await _db.batch(
          (b) => b.insertAll(_db.tripPoints, [
            for (final p in points) p.toCompanion(id),
          ], mode: InsertMode.insertOrIgnore),
        );
        await (_db.update(_db.tripRecords)..where(
              (t) => t.id.equals(id) & t.lastSeq.isSmallerThanValue(last),
            ))
            .write(TripRecordsCompanion(lastSeq: Value(last)));
      });
      imported = true;
      after = last;
      if (points.length < _readPage) break;
    }
    if (imported) _changes.add(null);
    return true;
  }

  /// Đổi thông tin chuyến + tăng `metaVersion` trong cùng một câu lệnh.
  Future<void> _setMeta(
    String id, {
    required String status,
    String? interruptReason,
    int? endedAtMs,
    double? distanceM,
    int? pausedMs,
  }) async {
    await _db.customUpdate(
      'UPDATE trips SET status = ?, interrupt_reason = ?, '
      'ended_at_ms = COALESCE(?, ended_at_ms), '
      'distance_m = COALESCE(?, distance_m), '
      'paused_ms = COALESCE(?, paused_ms), '
      'meta_version = meta_version + 1 WHERE id = ?',
      variables: [
        Variable.withString(status),
        Variable<String>(interruptReason),
        Variable<int>(endedAtMs),
        Variable<double>(distanceM),
        Variable<int>(pausedMs),
        Variable.withString(id),
      ],
      updates: {_db.tripRecords},
    );
    _changes.add(null);
  }

  Future<TripRow?> _row(String id) => (_db.select(
    _db.tripRecords,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  // ---------------------------------------------------------------------------
  // Gửi server
  // ---------------------------------------------------------------------------

  Expression<bool> _pending($TripRecordsTable t) =>
      t.metaVersion.isBiggerThan(t.syncedMetaVersion) |
      t.lastSeq.isBiggerThan(t.syncedSeq);

  @override
  Future<Result<List<String>>> pendingUploads() => guardDatabase(() async {
    final owner = _user.id;
    if (owner == null) return const <String>[];
    final rows = await (_db.select(
      _db.tripRecords,
    )..where((t) => _pending(t) & t.ownerId.equals(owner))).get();
    return [for (final r in rows) r.id];
  });

  @override
  Future<Result<bool>> uploadStep(String tripId) async {
    final read = await guardDatabase(() => _row(tripId));
    if (read case Err(:final failure)) return Err(failure);
    final row = read.valueOrNull;
    // Đổi tài khoản giữa vòng gửi → không gửi chuyến của người khác.
    if (row == null || row.ownerId == null || row.ownerId != _user.id) {
      return const Ok(false);
    }
    if (row.metaVersion > row.syncedMetaVersion) return await _uploadMeta(row);
    if (row.lastSeq > row.syncedSeq) return await _uploadPoints(row);
    return const Ok(false);
  }

  Future<Result<bool>> _uploadMeta(TripRow row) async {
    final sent = await guardApi(
      () => _remote.putTrip(row.id, row.toUploadDto()),
    );
    if (sent case Err(:final failure)) return Err(failure);
    // Chỉ ghi phiên bản đã gửi: đổi trong lúc gửi → vẫn còn chênh → gửi lại.
    return await guardDatabase(() async {
      await (_db.update(_db.tripRecords)..where(
            (t) =>
                t.id.equals(row.id) &
                t.syncedMetaVersion.isSmallerThanValue(row.metaVersion),
          ))
          .write(
            TripRecordsCompanion(syncedMetaVersion: Value(row.metaVersion)),
          );
      return await _hasWork(row.id);
    });
  }

  Future<Result<bool>> _uploadPoints(TripRow row) async {
    final read = await guardDatabase(
      () =>
          (_db.select(_db.tripPoints)
                ..where(
                  (p) =>
                      p.tripId.equals(row.id) &
                      p.seq.isBiggerThanValue(row.syncedSeq),
                )
                ..orderBy([(p) => OrderingTerm(expression: p.seq)])
                ..limit(batchSize))
              .get(),
    );
    if (read case Err(:final failure)) return Err(failure);
    final points = read.valueOrNull!;
    if (points.isEmpty) return const Ok(false);

    final sent = await guardApi(
      () =>
          _remote.putPoints(row.id, [for (final p in points) p.toUploadDto()]),
    );
    switch (sent) {
      case Err(failure: RequestFailure(statusCode: 404)):
        // Server không có chuyến (vd server khởi động lại, mất dữ liệu) →
        // gửi lại từ đầu: thông tin chuyến rồi toàn bộ điểm.
        return await guardDatabase(() async {
          await (_db.update(
            _db.tripRecords,
          )..where((t) => t.id.equals(row.id))).write(
            const TripRecordsCompanion(
              syncedMetaVersion: Value(0),
              syncedSeq: Value(0),
            ),
          );
          return true;
        });
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final ackSeq):
        if (ackSeq == row.syncedSeq) {
          // Đã gửi `syncedSeq + 1` mà server vẫn chưa nhận → DB trên máy thiếu
          // điểm giữa chừng; gửi lại cũng vậy → dừng, không lặp vô hạn.
          return Err(
            RequestFailure(409, 'seq gap after ${row.syncedSeq} (${row.id})'),
          );
        }
        // Có thể nhỏ hơn trước (server mất dữ liệu) → gửi lại từ đó.
        return await guardDatabase(() async {
          await (_db.update(_db.tripRecords)..where((t) => t.id.equals(row.id)))
              .write(TripRecordsCompanion(syncedSeq: Value(ackSeq)));
          return await _hasWork(row.id);
        });
    }
  }

  // ---------------------------------------------------------------------------
  // Chủ dữ liệu
  // ---------------------------------------------------------------------------

  @override
  Future<Result<int>> claimUnowned(String userId) => guardDatabase(() async {
    final claimed =
        await (_db.update(_db.tripRecords)..where((t) => t.ownerId.isNull()))
            .write(TripRecordsCompanion(ownerId: Value(userId)));
    if (claimed > 0) _changes.add(null);
    return claimed;
  });

  @override
  Future<Result<Map<String, int>>> pendingCountByOwner() =>
      guardDatabase(() async {
        final count = _db.tripRecords.id.count();
        final owner = _db.tripRecords.ownerId;
        final rows =
            await (_db.selectOnly(_db.tripRecords)
                  ..addColumns([owner, count])
                  ..where(_pending(_db.tripRecords) & owner.isNotNull())
                  ..groupBy([owner]))
                .get();
        return {for (final r in rows) r.read(owner)!: r.read(count)!};
      });

  /// Chạy trong hàng nhập ([_run]) để không xoá giữa lúc đang nhập điểm.
  /// Chuyến đang ghi / gián đoạn trên máy ([_activeId]) không xoá: journal
  /// native còn ghi tiếp, xoá hàng thì lần nhập sau tạo lại.
  @override
  Future<Result<int>> discardPending(String ownerId) => _run(() async {
    final rows = await (_db.select(
      _db.tripRecords,
    )..where((t) => _pending(t) & t.ownerId.equals(ownerId))).get();
    var removed = 0;
    for (final row in rows) {
      if (row.id == _activeId) continue;
      if (!row.journalDeleted) {
        // Không xoá được journal → giữ hàng: xoá hàng mà còn journal thì lần
        // mở app sau [_reconcile] nhập lại thành chuyến không chủ.
        final deleted = await guardNative(
          () => _client.deleteTripJournal(row.id),
        );
        if (deleted.isErr) continue;
      }
      await _db.transaction(() async {
        await (_db.delete(
          _db.tripPoints,
        )..where((p) => p.tripId.equals(row.id))).go();
        await (_db.delete(
          _db.tripRecords,
        )..where((t) => t.id.equals(row.id))).go();
      });
      removed++;
    }
    if (removed > 0) _changes.add(null);
    return removed;
  });

  Future<bool> _hasWork(String id) async {
    final row = await _row(id);
    return row != null &&
        (row.metaVersion > row.syncedMetaVersion ||
            row.lastSeq > row.syncedSeq);
  }

  /// Singleton sống cả app nên app không gọi; test gọi để dọn.
  @visibleForTesting
  Future<void> dispose() async {
    _stopTimer();
    await _statusSub.cancel();
    await _queue;
    await _changes.close();
  }
}
