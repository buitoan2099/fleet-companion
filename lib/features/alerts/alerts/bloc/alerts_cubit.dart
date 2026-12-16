import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/alerts/alerts/bloc/alerts_state.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'package:fleet_companion/features/alerts/alerts/bloc/alerts_state.dart';

/// Danh sách cảnh báo + sự cố. Nghe cả hai liên tục (khác Lịch sử): cảnh báo
/// sinh ra / file tải xong ngay lúc người dùng đang xem màn này.
@injectable
class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit(this._alerts, EvidenceRepository evidence)
    : super(const AlertsState()) {
    _alertsSub = _alerts.watchAlerts().listen(
      (alerts) =>
          emit(state.copyWith(alerts: alerts, loading: false, failure: null)),
      onError: _onError,
    );
    _incidentsSub = evidence.watchIncidents().listen(
      // Bỏ nháp rỗng: mở màn Báo sự cố rồi thoát – không có gì để xem lại.
      (items) => emit(
        state.copyWith(
          incidents: [
            for (final i in items)
              if (!i.isEmptyDraft) i,
          ],
        ),
      ),
      onError: _onError,
    );
  }

  final AlertRepository _alerts;
  late final StreamSubscription<List<Alert>> _alertsSub;
  late final StreamSubscription<List<IncidentOverview>> _incidentsSub;

  void _onError(Object e) => emit(
    state.copyWith(
      loading: false,
      failure: e is Failure ? e : StorageFailure('$e'),
    ),
  );

  void setTab(AlertsTab tab) => emit(state.copyWith(tab: tab));

  /// Danh sách tự cập nhật qua stream; trả kết quả để màn báo lỗi.
  Future<Result<Unit>> markRead(String id) => _alerts.markRead(id);

  Future<Result<Unit>> markAllRead() => _alerts.markAllRead();

  @override
  Future<void> close() async {
    await _alertsSub.cancel();
    await _incidentsSub.cancel();
    return await super.close();
  }
}
