import 'package:drift/drift.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:injectable/injectable.dart';

/// Truy vấn bảng `alerts`. Trả dòng Drift, không bắt lỗi, không đổi sang
/// entity – việc đó của `AlertRepositoryImpl`.
@lazySingleton
class AlertLocalSource {
  AlertLocalSource(this._db);

  final AppDatabase _db;

  /// Drift gắn transaction theo zone: hàm của source gọi bên trong [action]
  /// dùng chung transaction.
  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  /// Mới nhất trước.
  Stream<List<AlertRow>> watchLatest(int limit) =>
      (_db.select(_db.alerts)
            ..orderBy([(a) => OrderingTerm.desc(a.occurredAtMs)])
            ..limit(limit))
          .watch();

  Stream<int> watchUnreadCount() {
    final count = _db.alerts.id.count();
    final query = _db.selectOnly(_db.alerts)
      ..addColumns([count])
      ..where(_db.alerts.read.equals(false));
    return query.map((row) => row.read(count) ?? 0).watchSingle();
  }

  Stream<AlertRow?> watchById(String id) => (_db.select(
    _db.alerts,
  )..where((a) => a.id.equals(id))).watchSingleOrNull();

  /// Một dòng cùng [key] xảy ra sau [sinceMs] (nếu có).
  Future<AlertRow?> findRecent(String key, int sinceMs) =>
      (_db.select(_db.alerts)
            ..where(
              (a) =>
                  a.dedupeKey.equals(key) &
                  a.occurredAtMs.isBiggerThanValue(sinceMs),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<AlertRow> insert(AlertsCompanion row) =>
      _db.into(_db.alerts).insertReturning(row);

  Future<void> markRead(String id) =>
      (_db.update(_db.alerts)..where((a) => a.id.equals(id))).write(
        const AlertsCompanion(read: Value(true)),
      );

  /// Chỉ dòng chưa đọc → không phát lại stream khi đã đọc hết.
  Future<void> markAllRead() =>
      (_db.update(_db.alerts)..where((a) => a.read.equals(false))).write(
        const AlertsCompanion(read: Value(true)),
      );

  /// Chỉ dòng chưa xử lý → giữ thời điểm xử lý đầu tiên.
  Future<void> markHandled(String id, int atMs) =>
      (_db.update(
        _db.alerts,
      )..where((a) => a.id.equals(id) & a.handledAtMs.isNull())).write(
        AlertsCompanion(read: const Value(true), handledAtMs: Value(atMs)),
      );

  Future<void> setIncident(String id, String incidentId) =>
      (_db.update(_db.alerts)..where((a) => a.id.equals(id))).write(
        AlertsCompanion(incidentId: Value(incidentId)),
      );
}
