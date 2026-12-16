import 'package:drift/drift.dart';

/// Sổ thử lại của bộ đồng bộ – **không** chứa dữ liệu cần gửi (cái đó suy ra
/// từ bảng của module sở hữu, vd `trips.syncedSeq`). Mất bảng này chỉ làm thử
/// lại sớm hơn, không mất dữ liệu.
@DataClassName('SyncJobRow')
class SyncJobs extends Table {
  @override
  String get tableName => 'sync_jobs';

  /// `<loại>:<id>`, vd `trip:7f3c…`.
  TextColumn get key => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get nextAttemptAtMs => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  /// Lỗi không thử lại được (4xx): dừng tới khi người dùng bấm thử lại.
  BoolColumn get failed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {key};
}
