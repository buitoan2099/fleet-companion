import 'dart:async';

import 'package:vehicle_link/src/vehicle_link_api.g.dart';
import 'package:vehicle_link/src/vehicle_link_error_code.dart';

class ConnectionEvent {
  const ConnectionEvent({required this.connected, required this.reason});

  final bool connected;
  final String? reason;
}

class VehicleLinkClient implements VehicleLinkFlutterApi {
  /// broadcast: cho phép nhiều nơi cùng lắng nghe (Dashboard, Cubit khác...).
  final _connection = StreamController<ConnectionEvent>.broadcast();
  final VehicleLinkHostApi _hostApi;
  final Stream<TelemetrySnapshot> Function() _openTelemetry;
  final Stream<TrackPoint> Function() _openTrackPoints;
  final Stream<List<BleDevice>> Function() _openBleDevices;
  final _tripStatus = StreamController<TripStatus?>.broadcast();

  VehicleLinkClient({
    VehicleLinkHostApi? hostApi,
    Stream<TelemetrySnapshot> Function()? openTelemetry,
    Stream<TrackPoint> Function()? openTrackPoints,
    Stream<List<BleDevice>> Function()? openBleDevices,
  }) : _hostApi = hostApi ?? VehicleLinkHostApi(),
       _openTelemetry = openTelemetry ?? streamTelemetry,
       _openTrackPoints = openTrackPoints ?? streamTrackPoints,
       _openBleDevices = openBleDevices ?? _streamBleDevices {
    VehicleLinkFlutterApi.setUp(this);
  }

  /// Số liệu xe ~5 Hz do native đẩy lên (broadcast). Người nghe đầu tiên →
  /// native `onListen` bắt đầu tick; người cuối huỷ → `onCancel` dừng.
  ///
  /// `late final`: Pigeon tạo EventChannel mới mỗi lần gọi `streamTelemetry()`
  /// → chỉ gọi một lần, mọi nơi dùng chung stream này.
  late final Stream<TelemetrySnapshot> telemetry = _openTelemetry();

  /// Lỗi (BLE): [VehicleLinkErrorCode.notSupported] (máy không có BLE),
  /// [VehicleLinkErrorCode.bluetoothOff], [VehicleLinkErrorCode.permissionDenied],
  /// [VehicleLinkErrorCode.connectFailed], [VehicleLinkErrorCode.deviceIncompatible],
  /// [VehicleLinkErrorCode.vehicleNotResponding].
  ///
  /// [deviceId]: bắt buộc khi [source] là BLE (id trong [bleDevices]); simulator bỏ qua.
  Future<void> connect({
    SourceType source = SourceType.simulator,
    DrivingScenario scenario = DrivingScenario.city,
    String? deviceId,
  }) async {
    return _hostApi.connect(source, scenario, deviceId);
  }

  Future<void> disconnect() => _hostApi.disconnect();

  Future<bool> isConnected() => _hostApi.isConnected();

  /// Lỗi: [VehicleLinkErrorCode.notConnected].
  Future<VehicleInfo> getVehicleInfo() => _hostApi.getVehicleInfo();

  /// Lỗi: [VehicleLinkErrorCode.notConnected].
  Future<TelemetrySnapshot> readTelemetry() => _hostApi.readTelemetry();

  Future<void> setTelemetryPeriod(int periodMs) =>
      _hostApi.setTelemetryPeriod(periodMs);

  // ---------- Quyền vị trí ----------

  Future<LocationPermissionStatus> checkLocationPermission() =>
      _hostApi.checkLocationPermission();

  /// [background] = false: "khi dùng app"; true: "luôn cho phép" (phải đã có
  /// whenInUse; Android 11+ mở trang Cài đặt của app).
  /// Lỗi (Android): [VehicleLinkErrorCode.noActivity],
  /// [VehicleLinkErrorCode.requestInProgress].
  Future<LocationPermissionStatus> requestLocationPermission({
    required bool background,
  }) => _hostApi.requestLocationPermission(background);

  Future<void> openAppSettings() => _hostApi.openAppSettings();

  // ---------- Quyền thông báo ----------

  /// Android 13+: quyền `POST_NOTIFICATIONS`; Android < 13: công tắc thông báo
  /// của app (tắt → `deniedForever`, chỉ còn mở Cài đặt).
  Future<NotificationAccess> checkNotificationPermission() =>
      _hostApi.checkNotificationPermission();

  /// Hỏi nếu còn hỏi được; đã bị chặn thì trả ngay, không hiện gì.
  /// Lỗi (Android): [VehicleLinkErrorCode.noActivity],
  /// [VehicleLinkErrorCode.requestInProgress].
  Future<NotificationAccess> requestNotificationPermission() =>
      _hostApi.requestNotificationPermission();

  // ---------- Chuyến đi ----------

  /// Lỗi: [VehicleLinkErrorCode.permissionDenied], [VehicleLinkErrorCode.gpsOff],
  /// [VehicleLinkErrorCode.tripActive], [VehicleLinkErrorCode.startFailed].
  Future<String> startTrip(TripConfig config) => _hostApi.startTrip(config);

  Future<void> stopTrip() => _hostApi.stopTrip();

  /// Ghi tiếp chuyến đang gián đoạn (cùng id, seq nối tiếp).
  /// Lỗi: [VehicleLinkErrorCode.noTrip], [VehicleLinkErrorCode.tripActive],
  /// [VehicleLinkErrorCode.permissionDenied], [VehicleLinkErrorCode.gpsOff],
  /// [VehicleLinkErrorCode.startFailed].
  Future<void> resumeTrip(TripConfig config) => _hostApi.resumeTrip(config);

  /// Chuyến native đang giữ (đang ghi hoặc bị gián đoạn); `null` = không có.
  Future<TripStatus?> currentTrip() => _hostApi.currentTrip();

  /// Điểm trong journal có seq > [afterSeq], tối đa [limit] điểm.
  Future<List<TrackPoint>> readTrackPoints(
    String tripId, {
    int afterSeq = 0,
    int limit = 1000,
  }) => _hostApi.readTrackPoints(tripId, afterSeq, limit);

  /// Id các chuyến còn journal trên máy (kể cả chuyến đang ghi).
  Future<List<String>> listTripJournals() => _hostApi.listTripJournals();

  /// Xoá journal đã nhập xong.
  /// Lỗi: [VehicleLinkErrorCode.tripActive] nếu chuyến chưa kết thúc.
  Future<void> deleteTripJournal(String tripId) =>
      _hostApi.deleteTripJournal(tripId);

  /// `true` một lần sau khi người dùng bấm thông báo chuyến đi (Android).
  Future<bool> consumeOpenTripRequest() => _hostApi.consumeOpenTripRequest();

  // ---------- Bluetooth ----------

  /// iOS: chưa hỏi quyền → [BluetoothState.unauthorized] (đọc trạng thái không hiện
  /// hộp thoại); gọi [requestBluetoothPermission] trước.
  Future<BluetoothState> bluetoothState() => _hostApi.bluetoothState();

  /// `true` = đã đủ quyền quét + kết nối. `false` mà hệ thống không hỏi lại được
  /// → mở Cài đặt ([openAppSettings]).
  /// Lỗi (Android): [VehicleLinkErrorCode.noActivity],
  /// [VehicleLinkErrorCode.requestInProgress].
  Future<bool> requestBluetoothPermission() =>
      _hostApi.requestBluetoothPermission();

  /// Quét trong [timeout] rồi tự dừng; kết quả qua [bleDevices]. Gọi lại = quét
  /// lại từ đầu (Android: không quá 5 lần / 30 s, lần sau im lặng).
  /// Lỗi: [VehicleLinkErrorCode.bluetoothOff],
  /// [VehicleLinkErrorCode.permissionDenied] (message `'bluetooth'`),
  /// [VehicleLinkErrorCode.notSupported].
  Future<void> startBleScan({Duration timeout = const Duration(seconds: 15)}) =>
      _hostApi.startBleScan(timeout.inMilliseconds);

  Future<void> stopBleScan() => _hostApi.stopBleScan();

  /// Cả danh sách thiết bị mỗi lần đổi (≤ 1 lần / giây), bộ đọc OBD trước, rồi
  /// RSSI mạnh trước. Bắt đầu quét → phát danh sách rỗng ngay. `late final` cùng
  /// lý do với [telemetry].
  late final Stream<List<BleDevice>> bleDevices = _openBleDevices();

  /// Điểm live (broadcast) – có thể rơi; đủ điểm thì đọc [readTrackPoints].
  /// `late final` cùng lý do với [telemetry].
  late final Stream<TrackPoint> trackPoints = _openTrackPoints();

  /// Trạng thái chuyến do native đổi (bắt đầu, gián đoạn, dừng từ thông báo).
  Stream<TripStatus?> get tripStatusChanges => _tripStatus.stream;

  @override
  void onTripStatusChanged(TripStatus? status) => _tripStatus.add(status);

  /// Sự kiện kết nối do native gọi ngược lên (FlutterApi).
  Stream<ConnectionEvent> get connectionChanges => _connection.stream;

  @override
  void onConnectionChanged(bool connected, String? reason) {
    return _connection.add(
      ConnectionEvent(connected: connected, reason: reason),
    );
  }

  void dispose() {
    VehicleLinkFlutterApi.setUp(null);
    unawaited(_connection.close());
    unawaited(_tripStatus.close());
  }
}

/// Pigeon sinh `Stream<List>` (mất kiểu phần tử) → ép về `List<BleDevice>`.
Stream<List<BleDevice>> _streamBleDevices() =>
    streamBleDevices().map((list) => list.cast<BleDevice>());
