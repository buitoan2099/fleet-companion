import 'dart:isolate';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/history/trip_detail/bloc/trip_detail_state.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'package:fleet_companion/features/history/trip_detail/bloc/trip_detail_state.dart';

/// Chi tiết chuyến: đọc thông tin chuyến + lộ trình khi mở màn (lộ
/// trình rút gọn trong isolate). Sau "Thử lại" đồng bộ thì đọc lại thông tin.
@injectable
class TripDetailCubit extends Cubit<TripDetailState> {
  TripDetailCubit(this._history, this._sync) : super(const TripDetailState());

  final TripHistoryRepository _history;
  final SyncRepository _sync;

  Future<void> open(String tripId) async {
    emit(state.copyWith(tripId: tripId));
    await _loadTrip();
    await loadTrack();
  }

  Future<void> _loadTrip() async {
    final id = state.tripId;
    if (id == null) return;
    final result = await _history.getTrip(id);
    if (isClosed) return;
    // Lỗi đọc DB → coi như chưa có thông tin (màn hiện "không tìm thấy").
    emit(state.copyWith(trip: result.valueOrNull, tripLoaded: true));
  }

  /// Gọi lại được (nút "Thử lại" khi tải từ server lỗi).
  Future<void> loadTrack() async {
    final id = state.tripId;
    if (id == null) return;
    emit(state.copyWith(trackLoading: true, trackFailure: null));
    final result = await _history.loadPoints(id);
    if (isClosed) return;
    switch (result) {
      case Ok(value: final points):
        // Rút gọn vài nghìn điểm mất vài chục ms → isolate, không giật khi mở màn.
        final profile = await Isolate.run(() => TrackProfile.of(points));
        if (isClosed) return;
        emit(state.copyWith(profile: profile, trackLoading: false));
      case Err(:final failure):
        emit(state.copyWith(trackFailure: failure, trackLoading: false));
    }
  }

  /// Nút "Thử lại" khi chuyến chưa đồng bộ – bỏ qua thời gian chờ thử lại,
  /// rồi đọc lại để thấy trạng thái mới.
  Future<void> syncNow() async {
    await _sync.syncNow(force: true);
    await _loadTrip();
  }
}
