import CoreBluetooth

/// Xe thật qua bộ đọc ELM327 BLE – bản Swift của `BleSource.kt`, cùng hành vi:
/// vòng đọc riêng ghi bản mới nhất, `snapshot()` không I/O; mất kết nối → "lost", tự nối
/// lại với backoff 1, 2, 4… ≤ 30 s → "reconnected"; không tự nối lại sau `disconnect()`.
/// Mọi thứ chạy trên main.
final class BleSource: VehicleSource {
    private static let unknown = "–"
    private static let defaultTankL = 45.0
    private static let slowPeriod: TimeInterval = 5
    private static let dtcPeriod: TimeInterval = 30
    private static let maxBackoff: UInt64 = 30

    private let transport: GattTransport
    private var latest: TelemetrySnapshot?
    private var pollTask: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var closedByUser = false

    private(set) var isConnected = false
    // OBD không có biển số / dung tích bình → mặc định (nhập ở Cài đặt – làm sau).
    private(set) var info: VehicleInfo
    var onConnectionChanged: ((Bool, String?) -> Void)?

    init(peripheral: CBPeripheral) {
        transport = GattTransport(peripheral: peripheral)
        info = VehicleInfo(
            vin: Self.unknown, model: peripheral.name ?? "OBD-II", plate: Self.unknown,
            fuelCapacityL: Self.defaultTankL)
    }

    /// `scenario` bỏ qua. Lỗi: connectFailed, deviceIncompatible, vehicleNotResponding.
    @MainActor
    func connect(scenario: DrivingScenario) async throws {
        closedByUser = false
        try await open()
    }

    func disconnect() {
        closedByUser = true
        reconnectTask?.cancel()
        reconnectTask = nil
        pollTask?.cancel()
        pollTask = nil
        transport.onLost = nil
        transport.close()
        isConnected = false
    }

    // Chưa đọc xong lượt đầu → mọi số nil (Bảng ĐK hiện "–").
    func snapshot() -> TelemetrySnapshot {
        latest ?? TelemetrySnapshot(dtcCodes: [], timestampMs: Self.nowMs())
    }

    // MARK: - nội bộ

    @MainActor
    private func open() async throws {
        transport.onLost = { [weak self] in self?.handleLost() }
        try await transport.open()
        let setup: Elm327.Setup
        do {
            setup = try await Elm327.initialize(transport)
        } catch let e as PigeonError {
            transport.close()
            throw e
        } catch {
            // Rớt giữa chừng lúc khởi tạo.
            transport.close()
            throw PigeonError(code: ErrorCode.connectFailed, message: "\(error)", details: nil)
        }
        if info.vin == Self.unknown, let vin = (try? await Elm327.readVin(transport)) ?? nil {
            info.vin = vin
        }
        isConnected = true
        pollTask = Task { @MainActor [weak self] in await self?.poll(setup) }
    }

    /// Mỗi lượt: tốc độ + vòng tua; mỗi 5 s: nhiên liệu + nước làm mát; mỗi 30 s: DTC.
    /// Hết giờ một lệnh → giữ số cũ; lỗi khác = mất kết nối → thoát.
    @MainActor
    private func poll(_ setup: Elm327.Setup) async {
        var speed: Double?
        var rpm: Int64?
        var fuel: Double?
        var coolant: Double?
        var dtc: [String] = []
        var slowAt: TimeInterval = 0
        var dtcAt: TimeInterval = 0
        do {
            while !Task.isCancelled {
                if setup.pids.contains(0x0D), let r = try await query("010D") { speed = ObdDecoder.speedKmh(r) }
                if setup.pids.contains(0x0C), let r = try await query("010C") { rpm = ObdDecoder.rpm(r) }
                let now = ProcessInfo.processInfo.systemUptime
                if now >= slowAt {
                    if setup.pids.contains(0x2F), let r = try await query("012F") { fuel = ObdDecoder.fuelPercent(r) }
                    if setup.pids.contains(0x05), let r = try await query("0105") { coolant = ObdDecoder.coolantC(r) }
                    slowAt = now + Self.slowPeriod
                }
                if now >= dtcAt {
                    if let codes = try await Elm327.readDtcs(transport, can: setup.can) { dtc = codes }
                    dtcAt = now + Self.dtcPeriod
                }
                // timestampMs = giờ đọc xong lượt → Dart biết dữ liệu cũ bao lâu.
                latest = TelemetrySnapshot(
                    speedKmh: speed, rpm: rpm, fuelPercent: fuel, coolantC: coolant,
                    dtcCodes: dtc, timestampMs: Self.nowMs())
            }
        } catch {
            NSLog("VehicleLink: dừng đọc OBD: \(error)")
        }
    }

    /// nil = hết giờ (giữ số cũ).
    @MainActor
    private func query(_ cmd: String) async throws -> String? {
        do {
            return try await transport.send(cmd)
        } catch is ObdTimeoutError {
            return nil
        }
    }

    private func handleLost() {
        guard !closedByUser, isConnected else { return }
        isConnected = false
        pollTask?.cancel()
        pollTask = nil
        onConnectionChanged?(false, "lost")
        reconnectTask = Task { @MainActor [weak self] in
            var wait: UInt64 = 1
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: wait * 1_000_000_000)
                guard let self, !self.closedByUser, !Task.isCancelled else { return }
                do {
                    try await self.open()
                    self.onConnectionChanged?(true, "reconnected")
                    return
                } catch {
                    NSLog("VehicleLink: nối lại thất bại: \(error)")
                }
                wait = min(wait * 2, Self.maxBackoff)
            }
        }
    }

    private static func nowMs() -> Int64 {
        Int64(Date().timeIntervalSince1970 * 1000)
    }
}
