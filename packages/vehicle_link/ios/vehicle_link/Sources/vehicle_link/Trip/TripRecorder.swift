import CoreLocation
import Foundation
import UIKit

protocol TripRecorderListener: AnyObject {
    /// Main thread. Điểm đã nằm trên đĩa trước khi được báo.
    func tripRecorder(didRecord point: TrackPoint)
    /// Main thread. `nil` = không còn chuyến.
    func tripRecorder(statusChanged status: TripStatus?)
}

/// Quyền vị trí + ghi chuyến bằng CLLocationManager (background location).
///
/// Chỉ dùng trên main thread: manager tạo trên main nên delegate cũng về main.
/// Trạng thái bền nằm trong UserDefaults để biết chuyến bị gián đoạn khi mở lại app.
final class TripRecorder: NSObject, CLLocationManagerDelegate {
    static let shared = TripRecorder()

    private enum Key {
        static let id = "vehicle_link.trip.id"
        static let startedAt = "vehicle_link.trip.startedAt"
        static let reason = "vehicle_link.trip.reason"
        static let title = "vehicle_link.trip.title"
        static let text = "vehicle_link.trip.text"
        static let interruptedTitle = "vehicle_link.trip.interruptedTitle"
        static let interruptedText = "vehicle_link.trip.interruptedText"
        static let paused = "vehicle_link.trip.pausedMs"
        static let stoppedAt = "vehicle_link.trip.interruptedAt"
        static let alive = "vehicle_link.trip.aliveAt"
    }

    /// Chu kỳ lưu giờ "còn sống" khi đang ghi. App bị hệ thống tắt không kịp báo
    /// gì → giờ dừng ghi ước lượng = nhịp cuối (hoặc điểm cuối) → sai tối đa một chu kỳ.
    /// Timer vẫn chạy khi ở nền vì app được giữ sống nhờ cập nhật vị trí.
    private static let heartbeatInterval: TimeInterval = 30

    weak var listener: TripRecorderListener?

    private let manager = CLLocationManager()
    private let defaults = UserDefaults.standard
    private var journal: TripJournal?
    /// Chuyến đang ghi TRONG process này; process mới thì nil dù UserDefaults còn chuyến.
    private var activeTripId: String?
    private var minInterval: TimeInterval = 1
    private var lastAccepted: Date?
    /// Quãng đường cho Live Activity (app tự tính lại từ journal ở Dart).
    private var distance = TripDistance()
    private var heartbeat: Timer?

    private var pendingPermission: ((LocationPermissionStatus) -> Void)?
    private var resignedDuringRequest = false

    private override init() {
        super.init()
        manager.delegate = self
        let center = NotificationCenter.default
        center.addObserver(
            self, selector: #selector(appWillResignActive),
            name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(
            self, selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification, object: nil)
        center.addObserver(
            self, selector: #selector(appDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification, object: nil)
        center.addObserver(
            self, selector: #selector(appWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification, object: nil)
        center.addObserver(
            self, selector: #selector(appWillTerminate),
            name: UIApplication.willTerminateNotification, object: nil)
    }

    // MARK: - Thông báo + Live Activity

    /// Vào nền khi đang ghi mà không có Live Activity → thông báo "Đang ghi" thay thế.
    @objc private func appDidEnterBackground() {
        guard activeTripId != nil, !TripLiveActivity.shared.isActive else { return }
        TripNotifier.showRecording(
            title: defaults.string(forKey: Key.title) ?? "",
            text: defaults.string(forKey: Key.text) ?? "")
    }

    @objc private func appWillEnterForeground() {
        TripNotifier.remove(TripNotifier.recordingId)
    }

    /// Người dùng vuốt tắt app khi đang ghi (app đang chạy nền nhờ vị trí nên iOS
    /// còn gọi hàm này): iOS sẽ dừng ghi → báo ngay, không đợi lần mở app sau.
    @objc private func appWillTerminate() {
        guard activeTripId != nil else { return }
        defaults.set("terminated", forKey: Key.reason)
        defaults.set(NSNumber(value: Self.nowMs()), forKey: Key.stoppedAt)
        stopUpdates()
        showInterruptedNotification()
        TripLiveActivity.shared.markInterrupted(distanceKm: distance.km, wait: true)
    }

    private func showInterruptedNotification() {
        TripNotifier.showInterrupted(
            title: defaults.string(forKey: Key.interruptedTitle) ?? "",
            text: defaults.string(forKey: Key.interruptedText) ?? "")
    }

    /// Mở app: Live Activity còn sót có thể lệch trạng thái thật → đồng bộ lại.
    func syncLiveActivity() {
        guard let status = current() else {
            TripLiveActivity.shared.sync(state: nil, distanceKm: 0)
            return
        }
        if status.state == .interrupted, let journal = try? TripJournal.forTrip(status.tripId) {
            TripLiveActivity.shared.sync(
                state: .interrupted, distanceKm: TripDistance.of(journal: journal).km)
        }
    }

    // MARK: - Journal

    /// Xoá journal của chuyến đã kết thúc. false = chuyến còn trong UserDefaults
    /// (đang ghi / gián đoạn chưa kết thúc) – điểm có thể chưa được nhập hết.
    /// Main thread: cùng thread ghi journal.
    func deleteJournal(tripId: String) throws -> Bool {
        if defaults.string(forKey: Key.id) == tripId { return false }
        let url = try TripJournal.fileURL(tripId)
        if FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
        return true
    }

    // MARK: - Quyền

    func permissionStatus(serviceEnabled: Bool? = nil) -> LocationPermissionStatus {
        let access: LocationAccess
        switch manager.authorizationStatus {
        case .authorizedAlways: access = .always
        case .authorizedWhenInUse: access = .whenInUse
        // iOS chỉ hỏi một lần: đã từ chối thì chỉ còn mở Cài đặt.
        case .denied, .restricted: access = .deniedForever
        case .notDetermined: access = .denied
        @unknown default: access = .denied
        }
        return LocationPermissionStatus(
            access: access,
            precise: manager.accuracyAuthorization == .fullAccuracy,
            serviceEnable: serviceEnabled ?? CLLocationManager.locationServicesEnabled())
    }

    /// Bước 1 (`background` = false): xin "Khi dùng app". Bước 2: xin "Luôn cho phép"
    /// – phải đã có whenInUse; iOS có thể không hiện hộp thoại (đã hỏi rồi / hoãn).
    func requestPermission(background: Bool, completion: @escaping (LocationPermissionStatus) -> Void) {
        finishPermissionRequest()  // yêu cầu cũ còn treo → trả trạng thái hiện tại
        let status = manager.authorizationStatus
        if !background {
            guard status == .notDetermined else { return completion(permissionStatus()) }
            pendingPermission = completion
            manager.requestWhenInUseAuthorization()
            return
        }
        guard status == .authorizedWhenInUse else { return completion(permissionStatus()) }
        pendingPermission = completion
        resignedDuringRequest = false
        manager.requestAlwaysAuthorization()
        // Chọn "Giữ khi dùng app" không đổi trạng thái → không có delegate; hộp thoại
        // không hiện thì app không resign active → sau 1 s trả trạng thái hiện tại.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self, !self.resignedDuringRequest else { return }
            self.finishPermissionRequest()
        }
    }

    private func finishPermissionRequest() {
        guard let completion = pendingPermission else { return }
        pendingPermission = nil
        completion(permissionStatus())
    }

    @objc private func appWillResignActive() {
        if pendingPermission != nil { resignedDuringRequest = true }
    }

    @objc private func appDidBecomeActive() {
        // Hộp thoại hệ thống vừa đóng.
        if resignedDuringRequest {
            resignedDuringRequest = false
            finishPermissionRequest()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        // Delegate cũng được gọi lúc tạo manager → chỉ xử lý khi đã có quyết định.
        if manager.authorizationStatus != .notDetermined { finishPermissionRequest() }
        if activeTripId != nil,
            manager.authorizationStatus == .denied || manager.authorizationStatus == .restricted
        {
            markInterrupted("permission")
        }
    }

    // MARK: - Chuyến

    /// Lỗi: TRIP_ACTIVE, PERMISSION_DENIED, GPS_OFF, START_FAILED.
    func start(config: TripConfig, serviceEnabled: Bool) throws -> String {
        if current()?.state == .recording {
            throw PigeonError(code: ErrorCode.tripActive, message: "Đang có chuyến đang ghi", details: nil)
        }
        try requireCanRecord(serviceEnabled: serviceEnabled)
        let id = UUID().uuidString
        let newJournal = try openJournal(id)
        let now = Self.nowMs()
        defaults.set(id, forKey: Key.id)
        defaults.set(NSNumber(value: now), forKey: Key.startedAt)
        defaults.set(NSNumber(value: now), forKey: Key.alive)
        [Key.reason, Key.paused, Key.stoppedAt].forEach(defaults.removeObject(forKey:))
        distance = TripDistance()
        startUpdates(id: id, journal: newJournal, config: config)
        return id
    }

    /// Ghi tiếp chuyến đang gián đoạn: cùng id, giờ bắt đầu, journal (seq nối tiếp).
    /// Khoảng từ lúc dừng ghi tới giờ cộng vào thời gian dừng (đồng hồ chuyến không đếm).
    /// Lỗi: NO_TRIP, TRIP_ACTIVE, PERMISSION_DENIED, GPS_OFF, START_FAILED.
    func resume(config: TripConfig, serviceEnabled: Bool) throws {
        // current() cũng đánh dấu "terminated" / "permission" nếu app đã bị tắt.
        guard let status = current() else {
            throw PigeonError(code: ErrorCode.noTrip, message: "Không có chuyến để ghi tiếp", details: nil)
        }
        if status.state == .recording {
            throw PigeonError(code: ErrorCode.tripActive, message: "Chuyến đang được ghi", details: nil)
        }
        try requireCanRecord(serviceEnabled: serviceEnabled)
        let reopened = try openJournal(status.tripId)
        let now = Self.nowMs()
        let stopped = status.interruptedAtMs ?? now
        defaults.set(NSNumber(value: status.pausedMs + max(0, now - stopped)), forKey: Key.paused)
        defaults.set(NSNumber(value: now), forKey: Key.alive)
        [Key.reason, Key.stoppedAt].forEach(defaults.removeObject(forKey:))
        // Live Activity hiện quãng đường cả chuyến, không từ 0.
        distance = TripDistance.of(journal: reopened)
        startUpdates(id: status.tripId, journal: reopened, config: config)
    }

    private func requireCanRecord(serviceEnabled: Bool) throws {
        let p = permissionStatus(serviceEnabled: serviceEnabled)
        if p.access == .denied || p.access == .deniedForever {
            throw PigeonError(code: ErrorCode.permissionDenied, message: "Chưa có quyền vị trí", details: nil)
        }
        if !serviceEnabled {
            throw PigeonError(code: ErrorCode.gpsOff, message: "Dịch vụ vị trí đang tắt", details: nil)
        }
    }

    private func openJournal(_ id: String) throws -> TripJournal {
        do {
            return try TripJournal.forTrip(id)
        } catch {
            throw PigeonError(code: ErrorCode.startFailed, message: "\(error)", details: nil)
        }
    }

    private func startUpdates(id: String, journal newJournal: TripJournal, config: TripConfig) {
        defaults.set(config.notificationTitle, forKey: Key.title)
        defaults.set(config.notificationText, forKey: Key.text)
        defaults.set(config.interruptedTitle, forKey: Key.interruptedTitle)
        defaults.set(config.interruptedText, forKey: Key.interruptedText)
        TripNotifier.removeAll()
        journal = newJournal
        activeTripId = id
        lastAccepted = nil
        minInterval = TimeInterval(config.intervalMs) / 1000
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = config.distanceFilterM
        manager.activityType = .automotiveNavigation
        // Mặc định true: iOS tự dừng khi xe đứng lâu → mất điểm khi chạy lại.
        manager.pausesLocationUpdatesAutomatically = false
        // Cần UIBackgroundModes = location trong Info.plist của app, thiếu → crash.
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true
        manager.startUpdatingLocation()
        startHeartbeat()
        notifyStatus()
        let startedMs = int64(Key.startedAt) ?? Self.nowMs()
        // Đồng hồ Live Activity đếm từ mốc này → bỏ qua thời gian dừng.
        let clockStartMs = startedMs + (int64(Key.paused) ?? 0)
        TripLiveActivity.shared.start(
            startedAt: Date(timeIntervalSince1970: Double(clockStartMs) / 1000),
            title: config.notificationTitle,
            interruptedTitle: config.interruptedTitle,
            interruptedText: config.interruptedText,
            distanceKm: distance.km)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let journal else { return }
        for loc in locations {
            // iOS không có chu kỳ → lọc theo thời gian cho gần intervalMs.
            if let last = lastAccepted, loc.timestamp.timeIntervalSince(last) < minInterval * 0.9 {
                continue
            }
            lastAccepted = loc.timestamp
            do {
                let point = try journal.append(
                    lat: loc.coordinate.latitude, lng: loc.coordinate.longitude,
                    speed: loc.speed >= 0 ? loc.speed : nil,  // < 0 = không hợp lệ
                    heading: loc.course >= 0 ? loc.course : nil,
                    accuracy: loc.horizontalAccuracy >= 0 ? loc.horizontalAccuracy : nil,
                    timestampMs: Int64(loc.timestamp.timeIntervalSince1970 * 1000))
                listener?.tripRecorder(didRecord: point)
                distance.add(point)
                TripLiveActivity.shared.update(
                    distanceKm: distance.km, speedKmh: point.speedMps.map { $0 * 3.6 })
            } catch {
                // Không ghi được (đầy bộ nhớ…) → dừng và báo, không im lặng mất điểm.
                NSLog("TripRecorder: ghi journal thất bại: \(error)")
                markInterrupted("error")
                return
            }
        }
    }

    func current() -> TripStatus? {
        guard let id = defaults.string(forKey: Key.id) else { return nil }
        let stored = activeTripId == id ? nil : try? TripJournal.forTrip(id)
        var reason = defaults.string(forKey: Key.reason)
        if reason == nil, activeTripId != id {
            // UserDefaults nói đang ghi mà process này không ghi → app đã bị tắt.
            // Giờ tắt không biết → lần cuối còn ghi được (nhịp sống / điểm cuối).
            let status = manager.authorizationStatus
            reason = status == .denied || status == .restricted ? "permission" : "terminated"
            defaults.set(reason, forKey: Key.reason)
            defaults.set(NSNumber(value: lastAlive(stored)), forKey: Key.stoppedAt)
        }
        let lastSeq = activeTripId == id ? journal?.lastSeq : stored?.lastSeq
        return TripStatus(
            tripId: id,
            startedAtMs: int64(Key.startedAt) ?? 0,
            lastSeq: lastSeq ?? 0,
            state: reason == nil ? .recording : .interrupted,
            pausedMs: int64(Key.paused) ?? 0,
            reason: reason,
            // Gián đoạn từ bản cũ (chưa lưu giờ dừng) → ước lượng.
            interruptedAtMs: reason == nil ? nil : int64(Key.stoppedAt) ?? lastAlive(stored))
    }

    /// Lần cuối chắc chắn còn ghi: nhịp sống, điểm cuối, giờ bắt đầu – lấy cái muộn nhất.
    private func lastAlive(_ journal: TripJournal?) -> Int64 {
        let candidates = [int64(Key.alive), journal?.lastTimestampMs(), int64(Key.startedAt)]
        return min(candidates.compactMap { $0 }.max() ?? Self.nowMs(), Self.nowMs())
    }

    private func int64(_ key: String) -> Int64? {
        (defaults.object(forKey: key) as? NSNumber)?.int64Value
    }

    private func startHeartbeat() {
        heartbeat?.invalidate()
        heartbeat = Timer.scheduledTimer(withTimeInterval: Self.heartbeatInterval, repeats: true) {
            [weak self] _ in
            guard let self, self.activeTripId != nil else { return }
            self.defaults.set(NSNumber(value: Self.nowMs()), forKey: Key.alive)
        }
    }

    /// Kết thúc chuyến: xoá trạng thái, GIỮ journal (Dart còn đọc / nhập DB).
    func stop() {
        stopUpdates()
        TripNotifier.removeAll()
        TripLiveActivity.shared.endAll()
        [Key.id, Key.startedAt, Key.reason, Key.paused, Key.stoppedAt, Key.alive]
            .forEach(defaults.removeObject(forKey:))
        listener?.tripRecorder(statusChanged: nil)
    }

    private func markInterrupted(_ reason: String) {
        stopUpdates()
        defaults.set(reason, forKey: Key.reason)
        defaults.set(NSNumber(value: Self.nowMs()), forKey: Key.stoppedAt)
        notifyStatus()
        showInterruptedNotification()
        TripLiveActivity.shared.markInterrupted(distanceKm: distance.km)
    }

    private func stopUpdates() {
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
        heartbeat?.invalidate()
        heartbeat = nil
        journal?.close()
        journal = nil
        activeTripId = nil
    }

    private func notifyStatus() {
        listener?.tripRecorder(statusChanged: current())
    }

    private static func nowMs() -> Int64 {
        Int64(Date().timeIntervalSince1970 * 1000)
    }
}
