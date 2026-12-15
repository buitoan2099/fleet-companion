import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'vehicle_link',
    dartOut: 'lib/src/vehicle_link_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut:
        'android/src/main/kotlin/com/demo/vehicle_link/VehicleLinkApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.demo.vehicle_link'),
    swiftOut: 'ios/vehicle_link/Sources/vehicle_link/VehicleLinkApi.g.swift',
    swiftOptions: SwiftOptions(),
  ),
)
// ---------- Kiểu dữ liệu ----------
/// Nguồn dữ liệu xe.
enum SourceType {
  /// Bộ giả lập viết bằng Kotlin/Swift – chạy được trên simulator, không cần phần cứng.
  simulator,

  /// Thiết bị OBD-II qua Bluetooth Low Energy.
  ble,
}

/// Kịch bản lái của simulator – quyết định dải tốc độ và sự cố sinh ra.
enum DrivingScenario {
  /// Nội thành: 0–60 km/h, tăng giảm liên tục như dừng đèn đỏ.
  city,

  /// Cao tốc: 80–110 km/h, khá đều.
  highway,

  /// Có sự cố: tốc độ dao động mạnh, sau ~20 giây phát sinh mã lỗi P0301.
  incident,
}

/// Thông tin cố định của xe, đọc một lần sau khi kết nối.
class VehicleInfo {
  VehicleInfo({
    required this.vin,
    required this.model,
    required this.plate,
    required this.fuelCapacityL,
  });

  /// Số khung (Vehicle Identification Number) – 17 ký tự, duy nhất cho mỗi xe.
  /// Ví dụ: `MHFXW42G8M4000001`.
  String vin;

  /// Hãng + dòng xe hiển thị cho người dùng. Ví dụ: `Toyota Vios`.
  String model;

  /// Biển số xe. Ví dụ: `51H-123.45`.
  String plate;

  /// Dung tích bình nhiên liệu, đơn vị **lít**.
  /// Dùng để đổi % nhiên liệu ra số lít / số km còn đi được.
  double fuelCapacityL;
}

/// Một lần đọc số liệu xe tại một thời điểm.
///
/// Các số đo là nullable: `null` = xe không hỗ trợ PID đó hoặc chưa đọc được
/// (BLE: thiếu PID trong bảng `0100`, trả `NO DATA`). Simulator luôn có đủ.
class TelemetrySnapshot {
  TelemetrySnapshot({
    this.speedKmh,
    this.rpm,
    this.fuelPercent,
    this.coolantC,
    required this.dtcCodes,
    required this.timestampMs,
  });

  /// Tốc độ hiện tại, đơn vị **km/h**. Luôn ≥ 0.
  double? speedKmh;

  /// Vòng tua động cơ, đơn vị **vòng/phút (rpm)**. Xe đứng yên nổ máy ≈ 800.
  int? rpm;

  /// Nhiên liệu còn lại, tính bằng **%** dung tích bình (0–100).
  double? fuelPercent;

  /// Nhiệt độ nước làm mát động cơ, đơn vị **°C**.
  /// Bình thường 85–95; từ 105 trở lên là quá nóng.
  double? coolantC;

  /// Mã lỗi động cơ (DTC – Diagnostic Trouble Code) theo chuẩn OBD-II,
  /// ví dụ `P0301` = bỏ máy xi-lanh 1. Danh sách rỗng = không có lỗi.
  List<String> dtcCodes;

  /// Thời điểm đọc
  int timestampMs;
}

// ---------- Dart gọi xuống native ----------

/// Lỗi trả về là `PlatformException.code`; danh sách + ý nghĩa mã:
/// `VehicleLinkErrorCode` (lib/src/vehicle_link_error_code.dart). Native ném
/// bằng hằng `ErrorCode` (Kotlin / Swift), không gõ chuỗi.
@HostApi()
abstract class VehicleLinkHostApi {
  /// Lỗi (BLE): 'NOT_SUPPORTED' (máy không có BLE), 'BLUETOOTH_OFF',
  /// 'PERMISSION_DENIED' (message 'bluetooth'), 'CONNECT_FAILED',
  /// 'DEVICE_INCOMPATIBLE', 'VEHICLE_NOT_RESPONDING'.
  @async
  void connect(SourceType source, DrivingScenario scenario, String? deviceId);

  void disconnect();

  bool isConnected();

  /// Thông tin cố định của xe. Lỗi: 'NOT_CONNECTED' nếu chưa kết nối.
  @async
  VehicleInfo getVehicleInfo();

  /// Đọc số liệu một lần. Lỗi: 'NOT_CONNECTED' nếu chưa kết nối.
  @async
  TelemetrySnapshot readTelemetry();

  /// Chu kỳ telemetry (ms). Native kẹp vào [100, 2000]; đang tick thì đổi ngay.
  void setTelemetryPeriod(int periodMs);

  LocationPermissionStatus checkLocationPermission();

  /// Lỗi (Android): 'NO_ACTIVITY', 'REQUEST_IN_PROGRESS'.
  @async
  LocationPermissionStatus requestLocationPermission(bool background);

  void openAppSettings();

  /// Quyền hiện thông báo (Android 13+ `POST_NOTIFICATIONS`; iOS
  /// UNUserNotificationCenter). Android < 13: theo công tắc thông báo của app.
  @async
  NotificationAccess checkNotificationPermission();

  /// Hiện hộp thoại hệ thống nếu còn hỏi được; không thì trả trạng thái hiện tại.
  /// Lỗi (Android): 'NO_ACTIVITY', 'REQUEST_IN_PROGRESS'.
  @async
  NotificationAccess requestNotificationPermission();

  /// Lỗi: 'PERMISSION_DENIED' (chưa có whenInUse), 'GPS_OFF', 'TRIP_ACTIVE',
  /// 'START_FAILED'.
  @async
  String startTrip(TripConfig config);

  @async
  void stopTrip();

  /// Ghi tiếp chuyến đang **gián đoạn** (cùng id, cùng journal, seq nối tiếp).
  /// [config] gửi lại: chữ thông báo theo ngôn ngữ app hiện tại; iOS không lưu
  /// cấu hình chuyến. Lỗi: 'NO_TRIP', 'TRIP_ACTIVE' (đang ghi),
  /// 'PERMISSION_DENIED', 'GPS_OFF', 'START_FAILED'.
  @async
  void resumeTrip(TripConfig config);

  TripStatus? currentTrip();

  /// Đọc điểm có seq > [afterSeq], tối đa [limit] điểm, theo thứ tự seq.
  @async
  List<TrackPoint> readTrackPoints(String tripId, int afterSeq, int limit);

  /// Id các chuyến còn journal trên máy (kể cả chuyến đang ghi).
  @async
  List<String> listTripJournals();

  /// Xoá journal sau khi app đã nhập xong vào DB. Không có file → bỏ qua.
  /// Lỗi: 'TRIP_ACTIVE' nếu đó là chuyến đang ghi.
  @async
  void deleteTripJournal(String tripId);

  /// `true` một lần sau khi người dùng bấm thông báo chuyến đi (đang ghi /
  /// gián đoạn; iOS cả Live Activity) để mở app; đọc xong thì xoá. App gọi
  /// khi khởi động và mỗi lần quay lại từ nền.
  bool consumeOpenTripRequest();

  // ---------- BLE ----------

  /// @async: iOS chỉ biết trạng thái thật sau callback
  /// `centralManagerDidUpdateState` đầu tiên.
  @async
  BluetoothState bluetoothState();

  /// Quyền quét + kết nối: Android 12+ SCAN/CONNECT, ≤ 11 vị trí; iOS hỏi khi
  /// tạo CBCentralManager lần đầu. `true` = đã đủ quyền.
  /// Lỗi (Android): 'NO_ACTIVITY', 'REQUEST_IN_PROGRESS'.
  @async
  bool requestBluetoothPermission();

  /// Quét [timeoutMs] rồi tự dừng; kết quả qua `streamBleDevices`. Gọi lại khi
  /// đang quét → quét lại từ đầu. @async: iOS phải chờ biết trạng thái
  /// Bluetooth trước khi quét.
  /// Lỗi: 'BLUETOOTH_OFF', 'PERMISSION_DENIED' (message 'bluetooth'),
  /// 'NOT_SUPPORTED' (máy không có BLE).
  @async
  void startBleScan(int timeoutMs);

  void stopBleScan();
}

@FlutterApi()
abstract class VehicleLinkFlutterApi {
  /// Báo trạng thái kết nối thay đổi.
  void onConnectionChanged(bool connected, String? reason);

  void onTripStatusChanged(TripStatus? status);
}

@EventChannelApi()
abstract class VehicleLinkEventApi {
  TelemetrySnapshot streamTelemetry();

  TrackPoint streamTrackPoints();

  /// Cả danh sách mỗi lần đổi (≤ 1 lần / giây) – không phát từng thiết bị lẻ.
  /// Xếp: bộ đọc OBD trước, rồi RSSI mạnh trước.
  List<BleDevice> streamBleDevices();
}

// ---------- Vị trí + chuyến đi ----------
enum LocationAccess { denied, deniedForever, whenInUse, always }

/// denied: chưa cấp, còn hỏi được. deniedForever: chỉ còn mở Cài đặt.
enum NotificationAccess { granted, denied, deniedForever }

class LocationPermissionStatus {
  LocationPermissionStatus({
    required this.access,
    required this.precise,
    required this.serviceEnable,
  });

  LocationAccess access;

  /// false: Android chỉ cấp vị trí gần đúng (COARSE), iOS `reducedAccuracy`.
  bool precise;

  bool serviceEnable;
}

class TripConfig {
  TripConfig({
    required this.intervalMs,
    required this.distanceFilterM,
    required this.notificationTitle,
    required this.notificationText,
    required this.stopLabel,
    required this.interruptedTitle,
    required this.interruptedText,
  });

  /// Chu kỳ mong muốn (Android dùng trực tiếp; iOS không có chu kỳ → lọc theo thời gian).
  int intervalMs;

  /// Bỏ điểm cách điểm trước ít hơn chừng này mét.
  double distanceFilterM;

  /// Chữ trên thông báo foreground (Android).
  String notificationTitle;
  String notificationText;
  String stopLabel;

  /// Thông báo khi chuyến bị gián đoạn lúc app không mở (Android). iOS bỏ qua.
  String interruptedTitle;
  String interruptedText;
}

class TrackPoint {
  TrackPoint({
    required this.seq,
    required this.lat,
    required this.lng,
    this.speedMps,
    this.headingDeg,
    this.accuracyM,
    required this.timestampMs,
  });

  /// Số thứ tự trong chuyến, tăng dần từ 1, không lặp – khoá để đọc bù / nhập DB.
  int seq;
  double lat;
  double lng;
  double? speedMps;
  double? headingDeg;
  double? accuracyM;

  /// Giờ GPS của điểm (UTC, ms) – không phải giờ ghi.
  int timestampMs;
}

enum TripState { recording, interrupted }

class TripStatus {
  TripStatus({
    required this.tripId,
    required this.startedAtMs,
    required this.lastSeq,
    required this.state,
    required this.pausedMs,
    this.reason,
    this.interruptedAtMs,
  });

  String tripId;
  int startedAtMs;
  int lastSeq;
  TripState state;

  /// Tổng thời gian không ghi (app bị tắt / gián đoạn) của các lần đã ghi tiếp.
  /// Thời gian đã ghi = bây giờ − startedAtMs − pausedMs. Không gồm lần gián
  /// đoạn hiện tại (xem [interruptedAtMs]).
  int pausedMs;

  /// Khi `interrupted`: 'permission' | 'killed' | 'terminated' | 'error'.
  String? reason;

  /// Khi `interrupted`: lúc dừng ghi (ước lượng khi process bị kill: nhịp sống
  /// cuối / điểm cuối). Ghi tiếp → cộng (lúc ghi tiếp − giá trị này) vào [pausedMs].
  int? interruptedAtMs;
}

/// Một thiết bị BLE thấy khi quét.
class BleDevice {
  BleDevice({
    required this.id,
    this.name,
    required this.rssi,
    required this.likelyObd,
  });

  /// Android: địa chỉ MAC. iOS: `CBPeripheral.identifier` (UUID riêng cho app,
  /// không phải MAC) → "thiết bị đã dùng" lưu theo từng nền tảng.
  String id;
  String? name;

  /// dBm, càng gần 0 càng gần.
  int rssi;

  /// Quảng bá service UUID OBD hay gặp, hoặc tên gợi ý (OBD, ELM, V-LINK, iCar).
  bool likelyObd;
}

enum BluetoothState { on, off, unauthorized, unsupported }
