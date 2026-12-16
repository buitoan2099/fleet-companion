part of 'history_bloc.dart';

/// Event viết tay (sealed): chỉ gửi vào rồi xử lý, không cần `==` / `copyWith`.
sealed class HistoryEvent {
  const HistoryEvent();
}

/// Màn hiện lên (mở tab, quay lại từ chi tiết): đọc lại danh sách + thẻ tuần.
final class HistoryRefreshed extends HistoryEvent {
  const HistoryRefreshed();
}

/// Cuộn gần cuối danh sách → thêm một trang.
final class HistoryMoreRequested extends HistoryEvent {
  const HistoryMoreRequested();
}

/// Nút đồng bộ / kéo xuống làm mới: đồng bộ rồi đọc lại.
final class HistorySyncRequested extends HistoryEvent {
  const HistorySyncRequested();
}
