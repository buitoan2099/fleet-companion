import 'package:freezed_annotation/freezed_annotation.dart';

part 'ble_device.freezed.dart';

/// Thiết bị BLE thấy khi quét.
///
/// freezed: danh sách thiết bị nằm trong state của Cubit → cần `==` theo nội
/// dung để không emit lại khi native gửi cùng một danh sách.
@freezed
abstract class BleDevice with _$BleDevice {
  const factory BleDevice({
    /// Android: địa chỉ MAC. iOS: UUID hệ thống cấp (khác nhau giữa các máy).
    required String id,

    /// Cường độ tín hiệu (dBm), càng gần 0 càng mạnh.
    required int rssi,

    /// Tên quảng bá; nhiều thiết bị không gửi tên.
    String? name,

    /// Native đoán là bộ đọc OBD (tên / service UUID quen) – chỉ để xếp nhóm.
    @Default(false) bool likelyObd,
  }) = _BleDevice;
}

/// Thiết bị BLE đã kết nối thành công gần nhất (lưu lại giữa các lần mở app).
typedef LastBleDevice = ({String id, String? name});
