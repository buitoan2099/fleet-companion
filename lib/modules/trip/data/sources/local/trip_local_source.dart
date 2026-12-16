import 'package:drift/drift.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:injectable/injectable.dart';

/// Truy vấn bảng `trips` / `track_points`. Trả dòng Drift, không bắt lỗi,
/// không đổi sang entity.
///
/// Hiện chỉ có phần đọc cho lịch sử; `TripSyncRepositoryImpl` vẫn dùng thẳng
/// `AppDatabase` (chưa tách).
@lazySingleton
class TripLocalSource {
  TripLocalSource(this._db);

  final AppDatabase _db;

  /// Chuyến [status] của [ownerId], mới nhất trước; [beforeMs] → chỉ chuyến
  /// bắt đầu trước mốc đó (phân trang).
  Future<List<TripRow>> tripsOf(
    String ownerId, {
    required String status,
    required int limit,
    int? beforeMs,
  }) =>
      (_db.select(_db.tripRecords)
            ..where(
              (t) =>
                  t.status.equals(status) &
                  t.ownerId.equals(ownerId) &
                  (beforeMs == null
                      ? const Constant(true)
                      : t.startedAtMs.isSmallerThanValue(beforeMs)),
            )
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.startedAtMs,
                mode: OrderingMode.desc,
              ),
            ])
            ..limit(limit))
          .get();

  /// Chuyến [status] của [ownerId] bắt đầu từ [fromMs] trở đi.
  Future<List<TripRow>> tripsSince(
    String ownerId, {
    required String status,
    required int fromMs,
  }) =>
      (_db.select(_db.tripRecords)..where(
            (t) =>
                t.status.equals(status) &
                t.ownerId.equals(ownerId) &
                t.startedAtMs.isBiggerOrEqualValue(fromMs),
          ))
          .get();

  /// [ownerId] `null` → mọi chủ.
  Future<TripRow?> findTrip(String id, {String? ownerId}) =>
      (_db.select(_db.tripRecords)..where(
            (t) =>
                t.id.equals(id) &
                (ownerId == null
                    ? const Constant(true)
                    : t.ownerId.equals(ownerId)),
          ))
          .getSingleOrNull();

  /// Điểm của chuyến theo `seq` tăng dần.
  Future<List<TripPointRow>> pointsOf(String tripId) =>
      (_db.select(_db.tripPoints)
            ..where((p) => p.tripId.equals(tripId))
            ..orderBy([(p) => OrderingTerm(expression: p.seq)]))
          .get();
}
