import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/sync/domain/entities/pending_owner.dart';
import 'package:fleet_companion/modules/sync/domain/entities/sync_status.dart';

/// Quyết định **khi nào** gửi dữ liệu chờ lên server và thử lại khi lỗi.
/// Gửi gì / gửi thế nào do module sở hữu dữ liệu lo (vd `TripSyncRepository`).
///
/// Chạy khi: [start], mạng có lại, có dữ liệu mới, tới hạn thử lại (backoff
/// `2^n` giây, tối đa 5 phút). Chỉ chạy khi app đang chạy.
abstract interface class SyncRepository {
  /// Phát ngay tình trạng hiện tại khi nghe, sau đó mọi thay đổi.
  Stream<SyncStatus> watchStatus();

  /// Bắt đầu nghe mạng + dữ liệu mới và chạy lượt đầu. Gọi một lần khi app mở.
  void start();

  /// Chạy một lượt ngay. [force] bỏ qua thời gian chờ thử lại (vd vừa đăng nhập).
  Future<void> syncNow({bool force = false});

  /// Cho các mục lỗi 4xx thử lại (sau khi đã sửa nguyên nhân).
  Future<void> retryFailed();

  /// Chỉ gửi dữ liệu của người đang đăng nhập. Gọi ngay khi đăng nhập (trước
  /// [syncNow]): dữ liệu chưa có chủ (có từ trước khi lưu chủ, hoặc ghi khi
  /// chưa đăng nhập) về [userId]. Trả số mục đã gán.
  Future<Result<int>> claimUnowned(String userId);

  /// Dữ liệu chưa gửi xong theo tài khoản (mọi tài khoản trên máy, chỉ tài
  /// khoản có ít nhất một mục).
  Future<Result<List<PendingOwner>>> pendingByOwner();

  /// Xoá hẳn trên máy dữ liệu chưa gửi xong của [ownerId] (người dùng chọn
  /// huỷ). Chuyến đang ghi và nháp sự cố giữ lại.
  Future<Result<Unit>> discardOwner(String ownerId);
}
