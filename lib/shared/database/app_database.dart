import 'package:drift/drift.dart';
import 'package:fleet_companion/modules/alert/data/sources/local/alert_tables.dart';
import 'package:fleet_companion/modules/evidence/data/sources/local/evidence_tables.dart';
import 'package:fleet_companion/modules/sync/data/sources/local/sync_tables.dart';
import 'package:fleet_companion/modules/trip/data/sources/local/trip_tables.dart';

part 'app_database.g.dart';

/// Một database cho cả app: gom bảng của các module (ngoại lệ duy nhất được
/// import `modules/*/data`, xem `_allowed` trong test kiến trúc) để có
/// transaction chung khi cần.
@DriftDatabase(
  tables: [TripRecords, TripPoints, SyncJobs, Incidents, EvidenceItems, Alerts],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      //thêm bảng mới. Bảng cũ giữ nguyên dữ liệu
      if (from < 2) {
        await m.createTable(incidents);
        await m.createTable(evidenceItems);
      }
      if (from < 3) {
        await m.createTable(alerts);
        await m.createIndex(alertsKeyTime);
      }
      if (from < 4) {
        await m.addColumn(tripRecords, tripRecords.pausedMs);
      }
      if (from < 5) {
        await m.addColumn(evidenceItems, evidenceItems.durationMs);
      }
      if (from < 6) {
        // Sự cố có từ trước luôn được gửi tự động → coi như đã gửi, giữ
        // hành vi cũ (không kẹt ở nháp).
        await m.addColumn(incidents, incidents.submittedAtMs);
        await customStatement(
          'UPDATE incidents SET submitted_at_ms = occurred_at_ms',
        );
      }
      if (from < 7) {
        // Hàng cũ để NULL: người đăng nhập kế tiếp nhận (claimUnowned).
        await m.addColumn(tripRecords, tripRecords.ownerId);
        await m.addColumn(incidents, incidents.ownerId);
      }
    },
  );
}
