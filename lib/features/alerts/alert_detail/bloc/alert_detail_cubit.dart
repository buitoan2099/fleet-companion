import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/alerts/alert_detail/bloc/alert_detail_state.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'package:fleet_companion/features/alerts/alert_detail/bloc/alert_detail_state.dart';

/// Chi tiết cảnh báo. Router gọi [open].
@injectable
class AlertDetailCubit extends Cubit<AlertDetailState> {
  AlertDetailCubit(this._alerts, this._history, this._evidence)
    : super(const AlertDetailState());

  final AlertRepository _alerts;
  final TripHistoryRepository _history;
  final EvidenceRepository _evidence;

  /// Lộ trình vẽ quanh thời điểm cảnh báo.
  static const window = Duration(minutes: 2);

  StreamSubscription<Alert?>? _alertSub;
  StreamSubscription<List<Evidence>>? _evidenceSub;

  /// Chuyến / sự cố đã đọc cho cảnh báo – stream phát lại khi đổi cờ
  /// đọc / xử lý thì không đọc lại lộ trình.
  String? _trackOf;
  String? _evidenceOf;

  Future<void> open(String id) async {
    await _alertSub?.cancel();
    _alertSub = _alerts
        .watchAlert(id)
        .listen(
          _onAlert,
          // Không đọc được → như không tồn tại (màn có nút về danh sách).
          onError: (Object _) => emit(state.copyWith(loaded: true)),
        );
    // Mở màn = đã xem. Lỗi ghi: badge còn đếm, lần mở sau ghi lại.
    await _alerts.markRead(id);
  }

  void _onAlert(Alert? alert) {
    emit(state.copyWith(loaded: true, alert: alert));
    if (alert == null) return;
    final tripId = alert.tripId;
    if (tripId == null) {
      emit(state.copyWith(trackLoading: false));
    } else if (tripId != _trackOf) {
      _trackOf = tripId;
      unawaited(_loadTrack(alert));
    }
    final incidentId = alert.incidentId;
    if (incidentId != null && incidentId != _evidenceOf) {
      _evidenceOf = incidentId;
      unawaited(_evidenceSub?.cancel());
      _evidenceSub = _evidence
          .watchEvidence(incidentId)
          .listen(
            (files) => emit(state.copyWith(evidence: files)),
            onError: (Object _) {},
          );
    }
  }

  /// Đọc lại lộ trình (nút "Thử lại" khi điểm chỉ còn trên server mà mất mạng).
  Future<void> retryTrack() async {
    final alert = state.alert;
    if (alert != null) await _loadTrack(alert);
  }

  Future<void> _loadTrack(Alert alert) async {
    final tripId = alert.tripId!;
    emit(state.copyWith(trackLoading: true, trackFailure: null));
    final (points, trip) = await (
      _history.loadPoints(tripId),
      _history.getTrip(tripId),
    ).wait;
    if (isClosed) return;
    final tripAvailable = trip is Ok<TripSummary?> && trip.value != null;
    switch (points) {
      case Ok(value: final all):
        final track = pointsAround(all, alert.occurredAt);
        emit(
          state.copyWith(
            trackLoading: false,
            track: track,
            at: nearest(track, alert.occurredAt),
            tripAvailable: tripAvailable,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            trackLoading: false,
            trackFailure: failure,
            tripAvailable: tripAvailable,
          ),
        );
    }
  }

  /// Gắn giờ xử lý; giao diện đổi theo stream.
  Future<Result<Unit>> markHandled() async {
    final alert = state.alert;
    if (alert == null) return const Ok(unit);
    return await _alerts.markHandled(alert.id);
  }

  /// Sự cố của cảnh báo (tạo nếu chưa có, gắn vị trí gần thời điểm nhất) →
  /// trả id để mở màn Ghi nhận sự cố.
  Future<Result<String>> incident() async {
    final alert = state.alert;
    // Nút chỉ hiện khi đã có cảnh báo.
    if (alert == null) return const Err(UnknownFailure('alert not loaded'));
    if (alert.incidentId case final id?) return Ok(id);
    final created = await _evidence.createIncident(
      type: switch (alert.type) {
        AlertType.dtc => IncidentType.dtc,
        AlertType.lowFuel => IncidentType.lowFuel,
      },
      tripId: alert.tripId,
      lat: state.at?.lat,
      lng: state.at?.lng,
    );
    if (created case Ok(value: final id)) {
      final linked = await _alerts.linkIncident(alert.id, id);
      if (linked case Err(:final failure)) return Err(failure);
    }
    return created;
  }

  /// Điểm cách [at] không quá [window], theo thứ tự seq.
  static List<TrackPoint> pointsAround(List<TrackPoint> points, DateTime at) =>
      [
        for (final p in points)
          if (p.recordedAt.difference(at).abs() <= window) p,
      ];

  /// Điểm gần [at] nhất; `null` khi [points] rỗng.
  static TrackPoint? nearest(List<TrackPoint> points, DateTime at) {
    TrackPoint? best;
    Duration? bestGap;
    for (final p in points) {
      final gap = p.recordedAt.difference(at).abs();
      if (bestGap == null || gap < bestGap) {
        best = p;
        bestGap = gap;
      }
    }
    return best;
  }

  @override
  Future<void> close() async {
    await _alertSub?.cancel();
    await _evidenceSub?.cancel();
    return await super.close();
  }
}
