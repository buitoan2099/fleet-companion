import 'dart:async';
import 'dart:math' as math;

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/history/history/bloc/history_state.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/bloc/event_transformers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'package:fleet_companion/features/history/history/bloc/history_state.dart';

part 'history_event.dart';

/// Màn Lịch sử. Đọc DB **khi màn hiện lên** (không theo dõi liên tục).
///
/// **Bloc** (không Cubit) vì cần transformer:
/// - `HistoryRefreshed` **restartable**: hiện lại liên tục (đổi tab nhanh) →
///   bỏ lần đọc cũ, chỉ lấy kết quả lần cuối.
/// - `HistoryMoreRequested` **droppable**: cuộn nhanh bắn nhiều lần trong lúc
///   trang trước chưa về → bỏ các lần thừa.
/// - `HistorySyncRequested` **droppable**: bấm nút liên tục chỉ chạy một lượt.
@injectable
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc(this._history, this._sync) : super(const HistoryState()) {
    on<HistoryRefreshed>(
      (event, emit) => _reload(emit),
      transformer: restartable(),
    );
    on<HistoryMoreRequested>(_onMoreRequested, transformer: droppable());
    on<HistorySyncRequested>(_onSyncRequested, transformer: droppable());
  }

  final TripHistoryRepository _history;
  final SyncRepository _sync;

  /// Đọc lại từ đầu, **giữ số chuyến đang hiện** (đã cuộn 3 trang thì đọc lại
  /// 3 trang) → quay lại từ màn chi tiết không bị nhảy về đầu danh sách.
  Future<void> _reload(Emitter<HistoryState> emit) async {
    final limit = math.max(historyPageSize, state.trips.length);
    // Lấy dư 1 chuyến để biết còn trang sau mà không cần đếm.
    final page = await _history.listTrips(limit: limit + 1);
    // Tính lại "hôm nay" mỗi lần → để màn qua nửa đêm vẫn đúng tuần.
    final now = DateTime.now();
    final week = await _history.tripsSince(
      WeekStats.of(const [], now).firstDay,
    );
    switch (page) {
      case Ok(value: final trips):
        emit(
          state.copyWith(
            trips: trips.take(limit).toList(),
            hasMore: trips.length > limit,
            week: switch (week) {
              Ok(value: final w) => WeekStats.of(w, now),
              Err() => state.week,
            },
            loading: false,
            loadingMore: false,
            failure: null,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(loading: false, failure: failure));
    }
  }

  Future<void> _onMoreRequested(
    HistoryMoreRequested event,
    Emitter<HistoryState> emit,
  ) async {
    if (state.loading || !state.hasMore || state.trips.isEmpty) return;
    final anchor = state.trips.last;
    emit(state.copyWith(loadingMore: true));
    // Handler chờ tới khi đọc xong → droppable bỏ các lần gọi chen giữa.
    final page = await _history.listTrips(
      limit: historyPageSize + 1,
      before: anchor.startedAt,
    );
    // Trong lúc đọc, danh sách đã được đọc lại (HistoryRefreshed) → trang này
    // nối vào danh sách cũ, bỏ để không lặp / sót.
    if (state.trips.lastOrNull != anchor) {
      emit(state.copyWith(loadingMore: false));
      return;
    }
    switch (page) {
      case Ok(value: final trips):
        emit(
          state.copyWith(
            trips: [...state.trips, ...trips.take(historyPageSize)],
            hasMore: trips.length > historyPageSize,
            loadingMore: false,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(loadingMore: false, failure: failure));
    }
  }

  Future<void> _onSyncRequested(
    HistorySyncRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(state.copyWith(syncing: true));
    await _sync.syncNow(force: true);
    // Không còn tự cập nhật → đọc lại để thấy chip "Đã đồng bộ".
    await _reload(emit);
    emit(state.copyWith(syncing: false));
  }
}
