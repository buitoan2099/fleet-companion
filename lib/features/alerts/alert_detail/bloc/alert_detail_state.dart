import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert_detail_state.freezed.dart';

@freezed
abstract class AlertDetailState with _$AlertDetailState {
  const factory AlertDetailState({
    /// Đã đọc DB lần đầu (phân biệt "đang tải" với "không tồn tại").
    @Default(false) bool loaded,
    Alert? alert,
    @Default(true) bool trackLoading,

    /// Điểm trong ±2 phút quanh thời điểm cảnh báo.
    @Default([]) List<TrackPoint> track,

    /// Điểm gần thời điểm cảnh báo nhất (trong [track]).
    TrackPoint? at,
    Failure? trackFailure,

    /// Chuyến đã kết thúc, mở được màn Chi tiết chuyến.
    @Default(false) bool tripAvailable,

    /// File bằng chứng của sự cố gắn với cảnh báo.
    @Default([]) List<Evidence> evidence,
  }) = _AlertDetailState;

  const AlertDetailState._();

  /// File đang chờ / đang tải lên – không tính nháp (chưa bấm "Gửi sự cố"
  /// thì không có gì tải).
  int get uploadingCount =>
      evidence.where((e) => e.state.isActive && !e.draft).length;

  /// Sự cố còn là nháp (có file nhưng chưa gửi).
  bool get draft => evidence.any((e) => e.draft);
}
