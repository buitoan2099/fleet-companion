import 'package:drift/drift.dart';

/// Cảnh báo trên máy. Chưa đồng bộ server (không có `metaVersion`).
@DataClassName('AlertRow')
@TableIndex(name: 'alerts_key_time', columns: {#dedupeKey, #occurredAtMs})
class Alerts extends Table {
  @override
  String get tableName => 'alerts';

  TextColumn get id => text()();

  /// Tên `AlertType`.
  TextColumn get type => text()();

  /// Khoá chống lặp (`dtc:P0301`, `lowFuel`) – tìm cảnh báo cùng khoá gần nhất.
  TextColumn get dedupeKey => text()();
  IntColumn get occurredAtMs => integer()();
  BoolColumn get read => boolean().withDefault(const Constant(false))();
  IntColumn get handledAtMs => integer().nullable()();
  TextColumn get tripId => text().nullable()();
  TextColumn get incidentId => text().nullable()();
  TextColumn get code => text().nullable()();
  RealColumn get fuelPercent => real().nullable()();
  RealColumn get speedKmh => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
