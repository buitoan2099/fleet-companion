import 'package:drift/drift.dart';

/// Sự cố. Gửi server qua hàng đợi B (`PUT /incidents/<id>`), cùng cách
/// `trips`: `metaVersion > syncedMetaVersion` = còn phải gửi.
@DataClassName('IncidentRow')
class Incidents extends Table {
  @override
  String get tableName => 'incidents';

  TextColumn get id => text()();
  TextColumn get tripId => text().nullable()();

  /// `dtc` / `lowFuel` / `other` (tên lạ → `other` khi đọc).
  TextColumn get type => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  IntColumn get occurredAtMs => integer()();

  /// `null` = nháp (không gửi gì). Có giá trị = người dùng đã bấm "Gửi sự cố".
  IntColumn get submittedAtMs => integer().nullable()();
  IntColumn get metaVersion => integer().withDefault(const Constant(1))();
  IntColumn get syncedMetaVersion => integer().withDefault(const Constant(0))();

  /// Id người tạo sự cố; bằng chứng thuộc chủ của sự cố (không có cột riêng).
  /// `null`: hàng có từ trước khi có cột này → người đăng nhập kế tiếp nhận.
  TextColumn get ownerId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Một file bằng chứng. `uploadedBytes` là bản sao offset của server (để UI
/// hiện tiến độ và gửi bước sau); lệch thì server trả 409 → HEAD lấy lại.
@DataClassName('EvidenceRow')
class EvidenceItems extends Table {
  @override
  String get tableName => 'evidence';

  TextColumn get id => text()();
  TextColumn get incidentId => text()();

  /// Đường dẫn file đã copy vào thư mục app.
  TextColumn get path => text()();
  TextColumn get fileName => text()();
  TextColumn get mime => text()();
  IntColumn get sizeBytes => integer()();

  /// `null` = chưa tính xong (app chết giữa lúc hash → bước gửi tính lại).
  TextColumn get sha256 => text().nullable()();

  /// `hashing` / `hashed` / `uploading` / `verified` / `mismatch` / `missingFile`.
  TextColumn get state => text()();
  TextColumn get uploadId => text().nullable()();
  IntColumn get uploadedBytes => integer().withDefault(const Constant(0))();
  IntColumn get chunkSize => integer().withDefault(const Constant(1 << 20))();
  IntColumn get createdAtMs => integer()();

  /// Thời lượng video (đọc `mvhd` lúc thêm file); `null` = ảnh, hoặc định
  /// dạng không đọc được.
  IntColumn get durationMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
