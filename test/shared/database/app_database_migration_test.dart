import 'package:drift/native.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('v3 → v7: paused_ms = 0, duration_ms = null, sự cố cũ coi như đã gửi, chưa có chủ', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          // trips + incidents + evidence đúng như schema 3 (chưa có
          // paused_ms, duration_ms, submitted_at_ms).
          raw
            ..execute(
              'CREATE TABLE trips (id TEXT NOT NULL PRIMARY KEY, '
              'started_at_ms INTEGER NOT NULL, ended_at_ms INTEGER, '
              'status TEXT NOT NULL, interrupt_reason TEXT, distance_m REAL, '
              'last_seq INTEGER NOT NULL DEFAULT 0, '
              'synced_seq INTEGER NOT NULL DEFAULT 0, '
              'meta_version INTEGER NOT NULL DEFAULT 1, '
              'synced_meta_version INTEGER NOT NULL DEFAULT 0, '
              'journal_deleted INTEGER NOT NULL DEFAULT 0)',
            )
            ..execute(
              'INSERT INTO trips (id, started_at_ms, ended_at_ms, status) '
              "VALUES ('old', 1000, 61000, 'finished')",
            )
            ..execute(
              'CREATE TABLE evidence (id TEXT NOT NULL PRIMARY KEY, '
              'incident_id TEXT NOT NULL, path TEXT NOT NULL, '
              'file_name TEXT NOT NULL, mime TEXT NOT NULL, '
              'size_bytes INTEGER NOT NULL, sha256 TEXT, state TEXT NOT NULL, '
              'upload_id TEXT, uploaded_bytes INTEGER NOT NULL DEFAULT 0, '
              'chunk_size INTEGER NOT NULL DEFAULT 1048576, '
              'created_at_ms INTEGER NOT NULL)',
            )
            ..execute(
              'INSERT INTO evidence (id, incident_id, path, file_name, mime, '
              "size_bytes, state, created_at_ms) VALUES ('e1', 'i1', "
              "'i1/e1.mp4', 'clip.mp4', 'video/mp4', 10, 'verified', 1)",
            )
            ..execute(
              'CREATE TABLE incidents (id TEXT NOT NULL PRIMARY KEY, '
              "trip_id TEXT, type TEXT NOT NULL, note TEXT NOT NULL DEFAULT '', "
              'lat REAL, lng REAL, occurred_at_ms INTEGER NOT NULL, '
              'meta_version INTEGER NOT NULL DEFAULT 1, '
              'synced_meta_version INTEGER NOT NULL DEFAULT 0)',
            )
            ..execute(
              'INSERT INTO incidents (id, type, occurred_at_ms) '
              "VALUES ('i1', 'dtc', 5000)",
            )
            ..userVersion = 3;
        },
      ),
    );
    addTearDown(db.close);

    final row = await (db.select(
      db.tripRecords,
    )..where((t) => t.id.equals('old'))).getSingle();
    expect(row.pausedMs, 0);
    expect(row.endedAtMs, 61000);

    final evidence = await db.select(db.evidenceItems).getSingle();
    expect(evidence.durationMs, isNull);
    expect(evidence.state, 'verified');

    // Trước v6 sự cố tạo ra là gửi luôn → không biến thành nháp.
    final incident = await db.select(db.incidents).getSingle();
    expect(incident.submittedAtMs, 5000);

    // v7: hàng cũ chưa có chủ → người đăng nhập kế tiếp nhận.
    expect(row.ownerId, isNull);
    expect(incident.ownerId, isNull);
  });
}
