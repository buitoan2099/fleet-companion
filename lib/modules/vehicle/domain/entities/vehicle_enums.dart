/// Nguồn dữ liệu xe. Tách khỏi enum của plugin để domain không phụ thuộc plugin.
enum VehicleSourceType { simulator, ble }

/// Kịch bản lái của simulator.
enum DrivingScenario { city, highway, incident }

/// Trạng thái Bluetooth của máy, kiểm theo thứ tự: không có phần cứng →
/// chưa cấp quyền → đang tắt → sẵn sàng.
enum BluetoothStatus { on, off, unauthorized, unsupported }
