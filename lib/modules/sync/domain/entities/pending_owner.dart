import 'package:freezed_annotation/freezed_annotation.dart';

part 'pending_owner.freezed.dart';

/// Dữ liệu chưa gửi xong của một tài khoản trên máy.
@freezed
abstract class PendingOwner with _$PendingOwner {
  const factory PendingOwner({
    required String ownerId,

    /// Chuyến còn thông tin / điểm chưa lên server.
    @Default(0) int trips,

    /// Sự cố đã gửi mà server chưa có đủ (thông tin hoặc file).
    @Default(0) int incidents,
  }) = _PendingOwner;

  const PendingOwner._();

  int get total => trips + incidents;
}
