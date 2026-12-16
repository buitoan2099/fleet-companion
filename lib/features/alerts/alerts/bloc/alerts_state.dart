import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'alerts_state.freezed.dart';

/// Tab lọc của màn Cảnh báo.
/// - `all`: cảnh báo + sự cố trộn theo thời gian.
/// - `unread`: chỉ cảnh báo chưa đọc (sự cố không có đã đọc / chưa đọc).
/// - `incidents`: chỉ sự cố.
enum AlertsTab { all, unread, incidents }

/// Một dòng của danh sách: cảnh báo hoặc sự cố. `sealed` viết tay – chỉ để
/// trộn và `switch`, không cần `==` / `copyWith`.
sealed class AlertsEntry {
  const AlertsEntry();

  DateTime get at;
}

final class AlertEntry extends AlertsEntry {
  const AlertEntry(this.alert);

  final Alert alert;

  @override
  DateTime get at => alert.occurredAt;
}

final class IncidentEntry extends AlertsEntry {
  const IncidentEntry(this.item);

  final IncidentOverview item;

  @override
  DateTime get at => item.incident.occurredAt;
}

/// freezed: list so sánh theo nội dung + `copyWith` đặt `failure` về `null`.
@freezed
abstract class AlertsState with _$AlertsState {
  const factory AlertsState({
    /// Mới nhất trước.
    @Default([]) List<Alert> alerts,

    /// Mới nhất trước, đã bỏ nháp rỗng.
    @Default([]) List<IncidentOverview> incidents,

    /// Chưa đọc xong cảnh báo lần đầu → skeleton.
    @Default(true) bool loading,
    @Default(AlertsTab.all) AlertsTab tab,
    Failure? failure,
  }) = _AlertsState;

  const AlertsState._();

  /// Danh sách của tab đang chọn, mới nhất trước.
  ///
  /// "Tất cả": sự cố tạo **từ một cảnh báo** không hiện riêng – đã có dòng
  /// cảnh báo (mở cảnh báo → bằng chứng), hiện thêm là trùng.
  List<AlertsEntry> get visible => switch (tab) {
    AlertsTab.unread => [
      for (final a in alerts)
        if (!a.read) AlertEntry(a),
    ],
    AlertsTab.incidents => [for (final i in incidents) IncidentEntry(i)],
    AlertsTab.all => _merged(),
  };

  List<AlertsEntry> _merged() {
    final linked = {for (final a in alerts) ?a.incidentId};
    return [
      for (final a in alerts) AlertEntry(a),
      for (final i in incidents)
        if (!linked.contains(i.incident.id)) IncidentEntry(i),
    ]..sort((a, b) => b.at.compareTo(a.at));
  }

  bool get hasUnread => alerts.any((a) => !a.read);
}
