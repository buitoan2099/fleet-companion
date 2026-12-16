import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert_badge_state.freezed.dart';

/// freezed: `copyWith` từng phần (số chưa đọc và cảnh báo mới đến riêng).
@freezed
abstract class AlertBadgeState with _$AlertBadgeState {
  const factory AlertBadgeState({
    @Default(0) int unread,

    /// Cảnh báo vừa tạo gần nhất – đổi → hiện toast.
    Alert? latest,
  }) = _AlertBadgeState;
}
