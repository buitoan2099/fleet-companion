import 'package:fleet_companion/core/result/result.dart';

/// Đưa chuyến từ journal native → DB trên máy → server.
///
/// Module `trip` sở hữu dữ liệu và biết gửi thế nào; module `sync` chỉ quyết
/// **khi nào** gửi và thử lại (mạng có lại, backoff).
///
/// Nhập journal chạy tự động khi có instance: theo trạng thái chuyến (đang ghi
/// → định kỳ, kết thúc → nhập hết rồi xoá journal) và dọn journal sót khi mở app.
abstract interface class TripSyncRepository {
  /// Có dữ liệu mới cần gửi (vừa nhập điểm, chuyến đổi trạng thái).
  Stream<void> get changes;

  /// Id các chuyến còn việc gửi lên server.
  Future<Result<List<String>>> pendingUploads();

  /// Gửi một bước của [tripId]: thông tin chuyến nếu đã đổi, nếu không thì
  /// một lô điểm. `Ok(true)` = còn việc. Lỗi mạng / server giữ nguyên trạng
  /// thái → gọi lại được bất cứ lúc nào, không trùng.
  Future<Result<bool>> uploadStep(String tripId);

  /// Gán [userId] làm chủ cho chuyến chưa có chủ (có từ trước khi lưu chủ,
  /// hoặc journal sót nhập khi chưa đăng nhập). Trả số chuyến đã gán.
  Future<Result<int>> claimUnowned(String userId);

  /// Số chuyến còn việc gửi, theo chủ (bỏ chuyến chưa có chủ).
  Future<Result<Map<String, int>>> pendingCountByOwner();

  /// Xoá hẳn chuyến chưa gửi xong của [ownerId] (hàng, điểm, journal native),
  /// trừ chuyến đang ghi trên máy. Trả số chuyến đã xoá.
  Future<Result<int>> discardPending(String ownerId);
}
