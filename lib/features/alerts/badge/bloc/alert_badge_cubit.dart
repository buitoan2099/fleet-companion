import 'dart:async';

import 'package:fleet_companion/features/alerts/badge/bloc/alert_badge_state.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'package:fleet_companion/features/alerts/badge/bloc/alert_badge_state.dart';

/// Badge số chưa đọc trên tab + cảnh báo mới (toast). Cấp ở khung tab → sống
/// suốt lúc đã đăng nhập.
@injectable
class AlertBadgeCubit extends Cubit<AlertBadgeState> {
  AlertBadgeCubit(AlertRepository alerts, AlertMonitor monitor)
    : super(const AlertBadgeState()) {
    _subs = [
      // Lỗi đọc DB: giữ số cũ – badge sai một lúc không đáng chặn màn.
      alerts.watchUnreadCount().listen(
        (n) => emit(state.copyWith(unread: n)),
        onError: (Object _) {},
      ),
      monitor.watchRaised().listen((a) => emit(state.copyWith(latest: a))),
    ];
  }

  late final List<StreamSubscription<Object>> _subs;

  @override
  Future<void> close() async {
    await Future.wait([for (final s in _subs) s.cancel()]);
    return await super.close();
  }
}
