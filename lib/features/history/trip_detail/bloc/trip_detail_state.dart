import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_detail_state.freezed.dart';

@freezed
abstract class TripDetailState with _$TripDetailState {
  const factory TripDetailState({
    String? tripId,
    TripSummary? trip,

    /// Đã đọc DB ít nhất một lần → `trip == null` nghĩa là không có chuyến.
    @Default(false) bool tripLoaded,

    /// Lộ trình đã rút gọn; `null` khi đang tải / lỗi.
    TrackProfile? profile,
    @Default(true) bool trackLoading,
    Failure? trackFailure,
  }) = _TripDetailState;
}
