import 'package:drift/drift.dart';

/// Chuyến đi trên máy. Trạng thái đồng bộ nằm **ngay trong dòng** (không có
/// hàng đợi riêng): thay đổi dữ liệu và đánh dấu "cần gửi" luôn cùng một câu
/// lệnh / transaction → không có lúc dữ liệu đổi mà quên gửi.
///
/// - Cần gửi thông tin chuyến: `metaVersion > syncedMetaVersion`.
/// - Cần gửi điểm: `lastSeq > syncedSeq`.
@DataClassName('TripRow')
class TripRecords extends Table {
  @override
  String get tableName => 'trips';

  /// Id do native tạo (UUID) – cũng là id trên server.
  TextColumn get id => text()();
  IntColumn get startedAtMs => integer()();

  /// Kết thúc: giờ kết thúc. Đang gián đoạn: giờ dừng ghi (ghi tiếp → xoá);
  /// kết thúc lúc còn gián đoạn → giữ giá trị này làm giờ kết thúc.
  IntColumn get endedAtMs => integer().nullable()();

  /// Tổng thời gian không ghi (app bị tắt / gián đoạn rồi ghi tiếp). Thời lượng
  /// chuyến = `endedAtMs − startedAtMs − pausedMs`.
  IntColumn get pausedMs => integer().withDefault(const Constant(0))();

  /// `recording` / `interrupted` / `finished`.
  TextColumn get status => text()();
  TextColumn get interruptReason => text().nullable()();
  RealColumn get distanceM => real().nullable()();

  /// seq lớn nhất đã nhập từ journal.
  IntColumn get lastSeq => integer().withDefault(const Constant(0))();

  /// seq server xác nhận có đủ (liền mạch từ 1) – gửi tiếp từ `syncedSeq + 1`.
  IntColumn get syncedSeq => integer().withDefault(const Constant(0))();

  /// Tăng mỗi lần thông tin chuyến đổi. Gửi xong ghi lại bản đã gửi: đổi trong
  /// lúc đang gửi vẫn còn chênh → gửi lại, không mất cập nhật.
  IntColumn get metaVersion => integer().withDefault(const Constant(1))();
  IntColumn get syncedMetaVersion => integer().withDefault(const Constant(0))();

  /// Id người dùng ghi chuyến (lúc tạo hàng). `null`: hàng có từ trước khi có
  /// cột này, hoặc ghi khi chưa đăng nhập → người đăng nhập kế tiếp nhận.
  /// Chỉ gửi / hiện chuyến của người đang đăng nhập.
  TextColumn get ownerId => text().nullable()();

  /// Journal native đã xoá (đã nhập đủ, chuyến đã kết thúc).
  BoolColumn get journalDeleted =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Điểm GPS. Khoá `(tripId, seq)` → nhập lại journal bao nhiêu lần cũng không trùng.
@DataClassName('TripPointRow')
class TripPoints extends Table {
  @override
  String get tableName => 'track_points';

  TextColumn get tripId => text()();
  IntColumn get seq => integer()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();

  /// Giờ GPS (ms, UTC).
  IntColumn get recordedAtMs => integer()();
  RealColumn get speedMps => real().nullable()();
  RealColumn get headingDeg => real().nullable()();
  RealColumn get accuracyM => real().nullable()();

  @override
  Set<Column> get primaryKey => {tripId, seq};
}
