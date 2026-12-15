import 'package:fleet_companion/core/result/result.dart';

/// Đưa sự cố + file bằng chứng lên server. Module `evidence` biết gửi thế nào;
/// module `sync` quyết **khi nào** gửi và thử lại (giống `TripSyncRepository`).
abstract interface class EvidenceSyncRepository {
  /// Có việc mới cần gửi (sự cố mới / đổi ghi chú, file vừa hash xong).
  Stream<void> get changes;

  /// Sự cố có thông tin chưa lên server.
  Future<Result<List<String>>> pendingIncidents();

  /// `PUT /incidents/<id>`. `Ok(true)` = còn việc (đổi trong lúc gửi).
  Future<Result<bool>> uploadIncident(String incidentId);

  /// File chưa `verified` / `mismatch` / `missingFile` (và không đang hash).
  Future<Result<List<String>>> pendingEvidence();

  /// Một việc: hash lại, tạo phiên, 1 chunk, hoặc complete. `Ok(true)` = còn việc.
  Future<Result<bool>> uploadStep(String evidenceId);

  /// Gán [userId] làm chủ cho sự cố chưa có chủ (có từ trước khi lưu chủ).
  /// Trả số sự cố đã gán.
  Future<Result<int>> claimUnowned(String userId);

  /// Số sự cố đã gửi mà server chưa có đủ (thông tin hoặc file), theo chủ.
  Future<Result<Map<String, int>>> pendingCountByOwner();

  /// Xoá hẳn trên máy các sự cố chưa gửi xong của [ownerId] (hàng + file).
  /// Nháp giữ lại. Trả số sự cố đã xoá.
  Future<Result<int>> discardPending(String ownerId);
}
