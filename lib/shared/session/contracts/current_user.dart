/// Người dùng đang giữ phiên trên máy – để module dữ liệu (trip, evidence,
/// sync) gắn chủ cho hàng mới và chỉ đọc / gửi hàng của người đó.
///
/// Interface nằm ở `shared/` để các module đó không phụ thuộc module `auth`
/// (đồ thị module không có cạnh tới `auth`). Module `auth` cài đặt.
abstract interface class CurrentUser {
  /// Id người dùng khi phiên `signedIn` hoặc `locked` (đã biết là ai, chỉ chưa
  /// mở khoá); `null` khi chưa đăng nhập.
  String? get id;
}
