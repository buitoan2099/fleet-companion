import 'package:fleet_companion/modules/evidence/domain/entities/incident.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'evidence.freezed.dart';

/// `hashing → hashed → uploading → verified`. Dừng hẳn: [mismatch] (server
/// tính hash khác, hoặc file trên máy đổi kích thước sau khi hash) ·
/// [missingFile] (file không còn đọc được).
enum EvidenceState {
  hashing,
  hashed,
  uploading,
  verified,
  mismatch,
  missingFile;

  /// Còn việc phải làm (đang kiểm / chờ / đang tải).
  bool get isActive => this == hashing || this == hashed || this == uploading;

  bool get isError => this == mismatch || this == missingFile;
}

enum EvidenceKind { photo, video }

/// Số file tối đa mỗi sự cố (server cũng chặn: `409 evidence_limit`).
abstract final class EvidenceLimits {
  static const maxVideos = 1;
  static const maxPhotos = 3;

  static int maxOf(EvidenceKind kind) => switch (kind) {
    EvidenceKind.photo => maxPhotos,
    EvidenceKind.video => maxVideos,
  };
}

/// Một file bằng chứng (ảnh / video) của một sự cố.
@freezed
abstract class Evidence with _$Evidence {
  const factory Evidence({
    required String id,
    required String incidentId,
    required String fileName,
    required EvidenceKind kind,
    required int sizeBytes,
    required EvidenceState state,
    required int uploadedBytes,
    required DateTime createdAt,
    String? sha256,

    /// Đường dẫn **tuyệt đối** đã resolve (để UI hiện ảnh) – repository tính
    /// khi đọc, không lưu (Drift chỉ giữ đường dẫn tương đối).
    String? localPath,

    /// Video: ảnh thu nhỏ (JPEG) tạo lúc thêm file. File có thể không tồn tại
    /// (tạo lỗi, video thêm trước khi có tính năng) → UI hiện icon.
    String? thumbnailPath,

    /// Video: thời lượng; `null` khi không đọc được.
    Duration? duration,

    /// Sự cố còn là nháp → file chỉ ở trên máy, chưa gửi.
    @Default(false) bool draft,
  }) = _Evidence;

  const Evidence._();

  double get progress => sizeBytes == 0 ? 0 : uploadedBytes / sizeBytes;
}

/// Phần của một sự cố trong [UploadSummary] (file chưa xong / lỗi của nó).
@freezed
abstract class IncidentUpload with _$IncidentUpload {
  const factory IncidentUpload({
    required String incidentId,
    required IncidentType type,
    required DateTime occurredAt,
    @Default(0) int activeCount,
    @Default(0) int errorCount,

    /// File đã `verified` của sự cố còn đang tải – cùng [activeCount] và
    /// [errorCount] cho biết số file hiện có (số giảm = có file bị xoá).
    @Default(0) int doneCount,
    @Default(0) int uploadedBytes,
    @Default(0) int totalBytes,
  }) = _IncidentUpload;

  const IncidentUpload._();

  /// Số file của sự cố đang được tính trong đợt tải.
  int get fileCount => activeCount + errorCount + doneCount;

  double get progress => totalBytes == 0 ? 0 : uploadedBytes / totalBytes;
}

/// Cho nút tròn nổi: tổng các file chưa xong / lỗi.
@freezed
abstract class UploadSummary with _$UploadSummary {
  const factory UploadSummary({
    /// `hashing` / `hashed` / `uploading`.
    @Default(0) int activeCount,

    /// `mismatch` / `missingFile`.
    @Default(0) int errorCount,
    @Default(0) int uploadedBytes,
    @Default(0) int totalBytes,

    /// Sự cố có file đang tải (hoặc lỗi) gần nhất – nút nổi mở màn Ghi nhận sự cố của nó.
    String? latestIncidentId,

    /// Từng sự cố còn file chưa xong / lỗi, sự cố có file thêm gần nhất trước.
    @Default(<IncidentUpload>[]) List<IncidentUpload> incidents,
  }) = _UploadSummary;

  const UploadSummary._();

  double get progress => totalBytes == 0 ? 0 : uploadedBytes / totalBytes;

  bool get isVisible => activeCount > 0 || errorCount > 0;
}
