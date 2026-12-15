import CoreLocation
import Flutter
import UIKit
import UserNotifications

public class VehicleLinkPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate,
    VehicleLinkHostApi
{

    private var source: VehicleSource?
    private let flutterApi: VehicleLinkFlutterApi?
    private var telemetryHandler: TelemetryStreamHandler?
    private var telemetryChannel: StreamTelemetryEventChannel?
    private let trackPointHandler = TrackPointStreamHandler()
    private var trackPointChannel: StreamTrackPointsEventChannel?
    private let bleDevicesHandler = BleDevicesStreamHandler()
    private var bleDevicesChannel: StreamBleDevicesEventChannel?
    private lazy var bleScanner = BleScanner { [weak self] in self?.bleDevicesHandler.send($0) }

    init(flutterApi: VehicleLinkFlutterApi) {
        self.flutterApi = flutterApi
        super.init()
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let messenger = registrar.messenger()
        let instance = VehicleLinkPlugin(
            flutterApi: VehicleLinkFlutterApi(binaryMessenger: messenger))
        VehicleLinkHostApiSetup.setUp(binaryMessenger: messenger, api: instance)

        let handler = TelemetryStreamHandler { [weak instance] in instance?.source
        }
        instance.telemetryHandler = handler
        instance.telemetryChannel = StreamTelemetryStreamHandler.register(
            with: messenger, streamHandler: handler)
        instance.trackPointChannel = StreamTrackPointsStreamHandler.register(
            with: messenger, streamHandler: instance.trackPointHandler)
        instance.bleDevicesChannel = StreamBleDevicesStreamHandler.register(
            with: messenger, streamHandler: instance.bleDevicesHandler)
        TripRecorder.shared.listener = instance
        // Bấm thông báo chuyến đi (UNUserNotificationCenter, AppDelegate chuyển tiếp)
        // và mở URL từ Live Activity (scene) → TripOpenRequest.
        registrar.addApplicationDelegate(instance)
        registrar.addSceneDelegate(instance)
        TripRecorder.shared.syncLiveActivity()
        // Bắt buộc: engine chỉ gọi detachFromEngine(for:) cho plugin đã publish.
        registrar.publish(instance)
    }

    // MARK: - Mở màn chuyến đi (thông báo / Live Activity)

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // Thông báo của plugin khác: để plugin đó gọi completionHandler.
        guard TripNotifier.isTripNotification(response) else { return }
        TripOpenRequest.request()
        completionHandler()
    }

    /// App chưa chạy, mở từ Live Activity: URL nằm trong connectionOptions.
    /// Trả false: không nhận "đã xử lý kết nối" (để Flutter dựng scene bình thường).
    public func scene(
        _ scene: UIScene, willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions?
    ) -> Bool {
        if connectionOptions?.urlContexts.contains(where: { TripOpenRequest.matches($0.url) }) == true {
            TripOpenRequest.request()
        }
        return false
    }

    /// App đang chạy, bấm Live Activity.
    public func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
        guard URLContexts.contains(where: { TripOpenRequest.matches($0.url) }) else { return false }
        TripOpenRequest.request()
        return true
    }

    /// Engine bị huỷ: gỡ handler để native không giữ tham chiếu tới engine cũ, ngắt nguồn dữ liệu.
    public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
        VehicleLinkHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: nil)
        telemetryChannel?.setStreamHandler(nil)
        telemetryChannel = nil
        telemetryHandler?.stop()
        telemetryHandler = nil
        releaseSource()
        // KHÔNG dừng chuyến: CLLocationManager vẫn ghi vào journal.
        trackPointChannel?.setStreamHandler(nil)
        trackPointChannel = nil
        bleScanner.stop()
        bleDevicesChannel?.setStreamHandler(nil)
        bleDevicesChannel = nil
        if TripRecorder.shared.listener === self { TripRecorder.shared.listener = nil }
    }

    func connect(source: SourceType, scenario: DrivingScenario, deviceId: String?) async throws {
        try await connectOnMain(source: source, scenario: scenario, deviceId: deviceId)
    }

    @MainActor
    private func connectOnMain(source: SourceType, scenario: DrivingScenario, deviceId: String?)
        async throws
    {
        telemetryHandler?.stop()
        releaseSource()
        let s: VehicleSource
        switch source {
        case .simulator:
            try await Task.sleep(nanoseconds: 600_000_000)
            s = SimulatorSource()
        case .ble:
            s = try await makeBleSource(deviceId: deviceId)
        }
        // Nguồn tự đổi trạng thái sau khi đã nối (BLE rớt / tự nối lại).
        s.onConnectionChanged = { [weak self] connected, reason in
            self?.notifyConnection(connected: connected, reason: reason)
            if connected { self?.telemetryHandler?.start() }  // vòng đẩy đã tự dừng khi mất kết nối
        }
        try await s.connect(scenario: scenario)  // lỗi từng lớp ném PigeonError riêng
        self.source = s
        notifyConnection(connected: true, reason: nil)
        telemetryHandler?.start()
    }

    /// Kiểm Bluetooth / quyền / id rồi tạo nguồn – chưa kết nối.
    @MainActor
    private func makeBleSource(deviceId: String?) async throws -> BleSource {
        try await requireBluetoothOn()
        guard let deviceId, let p = BleCentral.shared.peripheral(id: deviceId) else {
            throw PigeonError(
                code: ErrorCode.connectFailed, message: "Không tìm thấy thiết bị", details: deviceId)
        }
        bleScanner.stop()  // đang quét làm kết nối chậm
        return BleSource(peripheral: p)
    }

    /// Gỡ callback trước khi ngắt: nguồn cũ không được báo trạng thái nữa.
    private func releaseSource() {
        source?.onConnectionChanged = nil
        source?.disconnect()
        source = nil
    }

    func disconnect() throws {
        telemetryHandler?.stop()
        releaseSource()
        notifyConnection(connected: false, reason: "user")
    }

    func isConnected() throws -> Bool {
        return source?.isConnected == true
    }

    func getVehicleInfo() async throws -> VehicleInfo {
        return try requireSource().info
    }

    func readTelemetry() async throws -> TelemetrySnapshot {
        return try requireSource().snapshot()
    }

    func setTelemetryPeriod(periodMs: Int64) throws {
        let ms = min(max(periodMs, 100), 2000)
        telemetryHandler?.setPeriod(TimeInterval(ms) / 1000.0)
    }

    // MARK: - Quyền vị trí

    func checkLocationPermission() throws -> LocationPermissionStatus {
        TripRecorder.shared.permissionStatus()
    }

    func requestLocationPermission(background: Bool) async throws -> LocationPermissionStatus {
        await withCheckedContinuation { cont in
            DispatchQueue.main.async {
                TripRecorder.shared.requestPermission(background: background) {
                    cont.resume(returning: $0)
                }
            }
        }
    }

    // ---------- Quyền thông báo ----------
    // iOS không cần thông báo để ghi chuyến nền (hệ thống tự hiện chỉ báo vị trí);
    // quyền này cho cảnh báo (phanh gấp, geofence). iOS chỉ hỏi được một lần.

    func checkNotificationPermission() async throws -> NotificationAccess {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return Self.notificationAccess(settings.authorizationStatus)
    }

    func requestNotificationPermission() async throws -> NotificationAccess {
        let center = UNUserNotificationCenter.current()
        if await center.notificationSettings().authorizationStatus == .notDetermined {
            // Người dùng từ chối không phải lỗi → đọc lại trạng thái bên dưới.
            _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        }
        return Self.notificationAccess(await center.notificationSettings().authorizationStatus)
    }

    private static func notificationAccess(_ status: UNAuthorizationStatus) -> NotificationAccess {
        switch status {
        case .authorized, .provisional, .ephemeral: return .granted
        case .notDetermined: return .denied
        case .denied: return .deniedForever
        @unknown default: return .denied
        }
    }

    // MARK: - Bluetooth

    func bluetoothState() async throws -> BluetoothState {
        await BleCentral.shared.bluetoothState()
    }

    func requestBluetoothPermission() async throws -> Bool {
        await BleCentral.shared.requestPermission()
    }

    func startBleScan(timeoutMs: Int64) async throws {
        // Quét khi manager chưa .poweredOn → iOS bỏ qua (chỉ log "API MISUSE") → kiểm trước.
        try await requireBluetoothOn()
        await MainActor.run { bleScanner.start(timeout: TimeInterval(timeoutMs) / 1000) }
    }

    private func requireBluetoothOn() async throws {
        switch await BleCentral.shared.bluetoothState() {
        case .on:
            break
        case .off:
            throw PigeonError(code: ErrorCode.bluetoothOff, message: "Bluetooth đang tắt", details: nil)
        case .unauthorized:
            throw PigeonError(code: ErrorCode.permissionDenied, message: "bluetooth", details: nil)
        case .unsupported:
            throw PigeonError(code: ErrorCode.notSupported, message: "Máy không có BLE", details: nil)
        }
    }

    func stopBleScan() throws {
        bleScanner.stop()
    }

    func openAppSettings() throws {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    // MARK: - Chuyến đi

    func startTrip(config: TripConfig) async throws -> String {
        // Hàm này chạy ngoài main: hỏi dịch vụ vị trí ở đây (gọi trên main bị Xcode cảnh báo treo UI).
        let serviceEnabled = CLLocationManager.locationServicesEnabled()
        return try await MainActor.run {
            try TripRecorder.shared.start(config: config, serviceEnabled: serviceEnabled)
        }
    }

    func resumeTrip(config: TripConfig) async throws {
        let serviceEnabled = CLLocationManager.locationServicesEnabled()
        try await MainActor.run {
            try TripRecorder.shared.resume(config: config, serviceEnabled: serviceEnabled)
        }
    }

    func stopTrip() async throws {
        await MainActor.run { TripRecorder.shared.stop() }
    }

    func currentTrip() throws -> TripStatus? {
        TripRecorder.shared.current()
    }

    /// Bấm thông báo chuyến đi / Live Activity (xem TripNotifier, TripLiveActivity).
    func consumeOpenTripRequest() throws -> Bool {
        TripOpenRequest.consume()
    }

    func readTrackPoints(tripId: String, afterSeq: Int64, limit: Int64) async throws -> [TrackPoint] {
        // Đối tượng journal riêng để đọc: chỉ lấy tới "\n" cuối nên không đọc dòng đang ghi dở.
        try await Task.detached {
            try TripJournal.forTrip(tripId).readAfter(afterSeq, limit: Int(limit))
        }.value
    }

    func listTripJournals() async throws -> [String] {
        try await Task.detached { try TripJournal.listTripIds() }.value
    }

    func deleteTripJournal(tripId: String) async throws {
        let deleted = try await MainActor.run { try TripRecorder.shared.deleteJournal(tripId: tripId) }
        if !deleted {
            throw PigeonError(code: ErrorCode.tripActive, message: "Chuyến chưa kết thúc, không xoá journal", details: nil)
        }
    }

    private func requireSource() throws -> VehicleSource {
        guard let s = source, s.isConnected else {
            throw PigeonError(code: ErrorCode.notConnected, message: "Chưa kết nối xe", details: nil)
        }
        return s
    }

    private func notifyConnection(connected: Bool, reason: String?) {
        Task { @MainActor in
            do {
                try await flutterApi?.onConnectionChanged(connected: connected, reason: reason)
            } catch is CancellationError {
                // bị huỷ ≠ lỗi: bỏ qua, không log
            } catch {
                NSLog("VehicleLink: gửi trạng thái kết nối thất bại: \(error)")
            }
        }
    }
}

extension VehicleLinkPlugin: TripRecorderListener {
    func tripRecorder(didRecord point: TrackPoint) {
        trackPointHandler.send(point)
    }

    func tripRecorder(statusChanged status: TripStatus?) {
        Task { @MainActor in
            do {
                try await flutterApi?.onTripStatusChanged(status: status)
            } catch is CancellationError {
            } catch {
                NSLog("VehicleLink: gửi trạng thái chuyến thất bại: \(error)")
            }
        }
    }
}
