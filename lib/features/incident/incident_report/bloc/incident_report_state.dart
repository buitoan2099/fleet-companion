import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'incident_report_state.freezed.dart';

/// freezed: có `List` file cần so sánh theo nội dung + cập nhật từng phần.
@freezed
abstract class IncidentReportState with _$IncidentReportState {
  const factory IncidentReportState({
    /// `null` = đang tạo sự cố mới.
    String? incidentId,
    Incident? incident,
    @Default(<Evidence>[]) List<Evidence> evidence,

    /// Đang mở camera / copy file → khoá 2 nút chụp.
    @Default(false) bool capturing,

    /// Lỗi tạo sự cố (không mở được màn).
    Failure? openFailure,
  }) = _IncidentReportState;

  const IncidentReportState._();

  int get verifiedCount =>
      evidence.where((e) => e.state == EvidenceState.verified).length;

  /// Đã bấm "Gửi sự cố": file được tải lên, xoá file thì xoá cả trên server.
  bool get submitted => incident?.submitted ?? false;

  bool get canSubmit => !submitted && evidence.isNotEmpty;

  /// Gửi xong và mọi file đã lên server.
  bool get allUploaded =>
      submitted && evidence.isNotEmpty && verifiedCount == evidence.length;

  int countOf(EvidenceKind kind) =>
      evidence.where((e) => e.kind == kind).length;

  /// Số file loại [kind] còn thêm được (giới hạn mỗi sự cố).
  int remaining(EvidenceKind kind) =>
      (EvidenceLimits.maxOf(kind) - countOf(kind)).clamp(0, 1 << 20);

  bool canAdd(EvidenceKind kind) => remaining(kind) > 0;

  bool get canAddAny =>
      canAdd(EvidenceKind.photo) || canAdd(EvidenceKind.video);
}
