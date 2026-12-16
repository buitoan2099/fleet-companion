import 'package:drift/drift.dart';
import 'package:fleet_companion/modules/alert/domain/entities/alert.dart';
import 'package:fleet_companion/shared/database/app_database.dart';

/// Dòng Drift → entity. Chỉ lớp data dùng.
extension AlertRowMapper on AlertRow {
  /// `null` = loại bản app này không biết (DB từ bản mới hơn) → bỏ qua dòng.
  Alert? toEntity() {
    final type = AlertType.values.asNameMap()[this.type];
    if (type == null) return null;
    return Alert(
      id: id,
      type: type,
      occurredAt: _time(occurredAtMs),
      read: read,
      handledAt: handledAtMs == null ? null : _time(handledAtMs!),
      tripId: tripId,
      incidentId: incidentId,
      code: code,
      fuelPercent: fuelPercent,
      speedKmh: speedKmh,
    );
  }
}

/// Bản nháp → dòng mới (id do repository cấp).
extension AlertDraftMapper on AlertDraft {
  AlertsCompanion toCompanion(String id) => AlertsCompanion.insert(
    id: id,
    type: type.name,
    dedupeKey: key,
    occurredAtMs: occurredAt.millisecondsSinceEpoch,
    tripId: Value(tripId),
    code: Value(code),
    fuelPercent: Value(fuelPercent),
    speedKmh: Value(speedKmh),
  );
}

DateTime _time(int ms) => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
