import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/trip/data/mappers/trip_row_mappers.dart';
import 'package:fleet_companion/modules/trip/data/sources/local/trip_local_source.dart';
import 'package:fleet_companion/modules/trip/data/sources/remote/trip_remote_source.dart';
import 'package:fleet_companion/modules/trip/domain/entities/track_point.dart';
import 'package:fleet_companion/modules/trip/domain/entities/trip_summary.dart';
import 'package:fleet_companion/modules/trip/domain/repositories/trip_history_repository.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:fleet_companion/shared/session/contracts/current_user.dart';
import 'package:injectable/injectable.dart';

/// Đọc bảng `trips` / `track_points` (do `TripSyncRepositoryImpl` ghi).
/// Chỉ chuyến `finished` – chuyến đang ghi / gián đoạn còn ghi tiếp được.
/// Chỉ chuyến của người đang đăng nhập (cùng máy, nhiều tài xế).
/// Đọc một lần; màn tự đọc lại khi hiện lại.
@LazySingleton(as: TripHistoryRepository)
class TripHistoryRepositoryImpl implements TripHistoryRepository {
  TripHistoryRepositoryImpl(this._local, this._remote, this._user);

  final TripLocalSource _local;
  final TripRemoteSource _remote;
  final CurrentUser _user;

  static const _finished = 'finished';

  /// Chưa đăng nhập → không thấy chuyến nào (không truy vấn).
  @override
  Future<Result<List<TripSummary>>> listTrips({
    required int limit,
    DateTime? before,
  }) => guardDatabase(() async {
    final owner = _user.id;
    if (owner == null) return const <TripSummary>[];
    final rows = await _local.tripsOf(
      owner,
      status: _finished,
      limit: limit,
      beforeMs: before?.millisecondsSinceEpoch,
    );
    return [for (final r in rows) r.toSummary()];
  });

  @override
  Future<Result<List<TripSummary>>> tripsSince(DateTime from) =>
      guardDatabase(() async {
        final owner = _user.id;
        if (owner == null) return const <TripSummary>[];
        final rows = await _local.tripsSince(
          owner,
          status: _finished,
          fromMs: from.millisecondsSinceEpoch,
        );
        return [for (final r in rows) r.toSummary()];
      });

  @override
  Future<Result<TripSummary?>> getTrip(String tripId) =>
      guardDatabase(() async {
        final owner = _user.id;
        if (owner == null) return null;
        final row = await _local.findTrip(tripId, ownerId: owner);
        return row?.toSummary();
      });

  @override
  Future<Result<List<TrackPoint>>> loadPoints(String tripId) async {
    final local = await guardDatabase(() async {
      final trip = await _local.findTrip(tripId);
      final points = await _local.pointsOf(tripId);
      return (trip: trip, points: [for (final p in points) p.toEntity()]);
    });
    if (local case Err(:final failure)) return Err(failure);
    final (:trip, :points) = local.valueOrNull!;
    // Còn trên máy, hoặc chuyến không có điểm nào → không cần mạng.
    if (points.isNotEmpty || trip == null || trip.lastSeq == 0) {
      return Ok(points);
    }
    // Điểm đã bị dọn (đồng bộ xong quá `keepPointsFor`) → server là bản duy
    // nhất. Không ghi lại vào DB: chỉ để xem, ghi lại thì lần dọn sau lại xoá.
    final remote = await guardApi(() => _remote.getPoints(tripId));
    return switch (remote) {
      Ok(value: final dtos) => Ok([for (final d in dtos) d.toEntity()]),
      Err(:final failure) => Err(failure),
    };
  }
}
