import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'history_state.freezed.dart';

/// Số chuyến mỗi trang.
const historyPageSize = 20;

@freezed
abstract class HistoryState with _$HistoryState {
  const factory HistoryState({
    @Default(<TripSummary>[]) List<TripSummary> trips,

    /// Chưa đọc xong lần đầu → skeleton.
    @Default(true) bool loading,

    /// DB còn chuyến cũ hơn chuyến cuối danh sách.
    @Default(false) bool hasMore,

    /// Đang đọc trang tiếp theo → spinner cuối danh sách.
    @Default(false) bool loadingMore,
    WeekStats? week,
    @Default(false) bool syncing,

    /// Lần đọc gần nhất lỗi (DB). Giữ danh sách cũ nếu đã có.
    Failure? failure,
  }) = _HistoryState;
}
