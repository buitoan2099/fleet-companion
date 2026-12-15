import CoreBluetooth

/// ELM327 qua BLE: ghi lệnh vào đặc tính ghi, trả lời về từng mẩu qua notify tới dấu
/// nhắc '>'. Bản Swift của `GattTransport.kt`.
///
/// Khác Android: iOS tự xếp hàng thao tác GATT → không cần hàng đợi thao tác; chỉ cần
/// tuần tự hoá **lệnh ELM327** ([commandGate]) – ghi lệnh mới khi chưa có '>' thì ELM trả
/// `STOPPED` và huỷ lệnh đang chạy.
///
/// Mọi callback về main (manager tạo với queue .main); hàm async gắn `@MainActor` để
/// sau mỗi `await` vẫn ở main → state không cần khoá.
final class GattTransport: NSObject, ObdTransport, CBPeripheralDelegate {
    static let connectTimeout: TimeInterval = 10
    private static let stepTimeout: TimeInterval = 5

    let peripheral: CBPeripheral
    private var tx: CBCharacteristic?
    private var rx: CBCharacteristic?
    private var writeType: CBCharacteristicWriteType = .withResponse

    private let commandGate = AsyncGate()
    private var buffer = ""

    // Mỗi loại chờ một continuation; token để callback hết giờ không resume nhầm lần sau.
    private var connectWait: CheckedContinuation<Void, Error>?
    private var stepWait: CheckedContinuation<Void, Error>?
    private var replyWait: CheckedContinuation<String, Error>?
    private var token = 0

    /// Đã mở xong (qua lớp 2). Mất kết nối sau thời điểm này mới gọi [onLost].
    private var opened = false
    private var closed = false

    /// Mất kết nối không do [close]. Phần 7: BleSource xử lý.
    var onLost: (() -> Void)?

    init(peripheral: CBPeripheral) {
        self.peripheral = peripheral
        super.init()
        peripheral.delegate = self
    }

    enum GattError: Error {
        case timeout(String)
        case disconnected
        case closed
        case notConnected
    }

    // MARK: - Mở kết nối (lớp 2)

    /// Kết nối → tìm service / đặc tính → chọn cặp ghi + notify → bật notify.
    /// Lỗi: `ErrorCode.connectFailed`, `ErrorCode.deviceIncompatible`.
    @MainActor
    func open() async throws {
        closed = false
        let central = BleCentral.shared
        central.register(self)
        do {
            // iOS `connect` KHÔNG có timeout (chờ mãi tới khi thiết bị xuất hiện) → tự đặt.
            try await wait(\.connectWait, timeout: Self.connectTimeout, name: "connect") {
                central.manager.connect(self.peripheral, options: nil)
            }
            try await wait(\.stepWait, timeout: Self.stepTimeout, name: "discoverServices") {
                self.peripheral.discoverServices(nil)
            }
            for s in peripheral.services ?? [] where !ObdUuids.standardServices.contains(s.uuid) {
                try await wait(\.stepWait, timeout: Self.stepTimeout, name: "discoverCharacteristics") {
                    self.peripheral.discoverCharacteristics(nil, for: s)
                }
            }
        } catch {
            close()
            throw PigeonError(
                code: ErrorCode.connectFailed, message: "Không kết nối được thiết bị",
                details: "\(error)")
        }

        guard let (w, n) = Self.pick(peripheral.services ?? []) else {
            close()
            throw PigeonError(
                code: ErrorCode.deviceIncompatible, message: "Thiết bị không phải bộ đọc OBD",
                details: "Không có cặp đặc tính ghi + notify")
        }
        tx = w
        rx = n
        // Có .write (có xác nhận) thì dùng – không mất gói. Lệnh ELM ngắn (≤ 6 byte), mỗi lần
        // một lệnh → hàng đợi .withoutResponse không bao giờ đầy.
        writeType = w.properties.contains(.write) ? .withResponse : .withoutResponse
        do {
            try await wait(\.stepWait, timeout: Self.stepTimeout, name: "setNotifyValue") {
                self.peripheral.setNotifyValue(true, for: n)
            }
        } catch {
            close()
            throw PigeonError(
                code: ErrorCode.deviceIncompatible, message: "Không bật được notify",
                details: "\(error)")
        }
        opened = true
    }

    // MARK: - Gửi lệnh

    @MainActor
    func send(_ cmd: String, timeout: TimeInterval) async throws -> String {
        try await commandGate.run { try await self.sendNow(cmd, timeout: timeout) }
    }

    @MainActor
    private func sendNow(_ cmd: String, timeout: TimeInterval) async throws -> String {
        guard opened, let tx else { throw GattError.notConnected }
        buffer = ""
        do {
            return try await waitReply(timeout: timeout) {
                self.peripheral.writeValue(Data((cmd + "\r").utf8), for: tx, type: self.writeType)
            }
        } catch GattError.timeout {
            throw ObdTimeoutError(command: cmd)
        }
    }

    /// Ngắt hẳn, gỡ khỏi `BleCentral`. Gọi nhiều lần vô hại.
    func close() {
        closed = true
        opened = false
        failAll(GattError.closed)
        let central = BleCentral.shared
        if central.isCreated { central.manager.cancelPeripheralConnection(peripheral) }
        central.unregister(self)
    }

    // MARK: - Sự kiện từ BleCentral

    func didConnect() {
        resume(\.connectWait, nil)
    }

    func didFailToConnect(error: Error?) {
        resume(\.connectWait, error ?? GattError.disconnected)
    }

    func didDisconnect(error: Error?) {
        let wasOpen = opened
        opened = false
        failAll(error ?? GattError.disconnected)
        if wasOpen && !closed {
            BleCentral.shared.unregister(self)
            onLost?()
        }
    }

    // MARK: - CBPeripheralDelegate

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        resume(\.stepWait, error)
    }

    func peripheral(
        _ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?
    ) {
        resume(\.stepWait, error)
    }

    func peripheral(
        _ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        resume(\.stepWait, error)
    }

    func peripheral(
        _ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?
    ) {
        // Chỉ có với .withResponse. Thành công → vẫn chờ trả lời qua notify.
        if let error, let c = replyWait {
            replyWait = nil
            c.resume(throwing: error)
        }
    }

    func peripheral(
        _ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?
    ) {
        guard characteristic.uuid == rx?.uuid, let data = characteristic.value else { return }
        buffer += String(decoding: data, as: UTF8.self)
        guard let i = buffer.firstIndex(of: ">") else { return }
        let text = buffer[..<i]
            .replacingOccurrences(of: "\r", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        buffer = ""
        if let c = replyWait {
            replyWait = nil
            c.resume(returning: text)
        }
    }

    // MARK: - nội bộ

    /// Bắt đầu thao tác [start], chờ callback của nó resume continuation ở [slot].
    /// Hết [timeout] → `GattError.timeout`.
    @MainActor
    private func wait(
        _ slot: ReferenceWritableKeyPath<GattTransport, CheckedContinuation<Void, Error>?>,
        timeout: TimeInterval, name: String, _ start: @escaping () -> Void
    ) async throws {
        token += 1
        let mine = token
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
            self[keyPath: slot] = c
            start()
            DispatchQueue.main.asyncAfter(deadline: .now() + timeout) { [weak self] in
                guard let self, self.token == mine else { return }
                if name == "connect" { BleCentral.shared.manager.cancelPeripheralConnection(self.peripheral) }
                self.resume(slot, GattError.timeout(name))
            }
        }
    }

    @MainActor
    private func waitReply(timeout: TimeInterval, _ start: @escaping () -> Void) async throws -> String {
        token += 1
        let mine = token
        return try await withCheckedThrowingContinuation { (c: CheckedContinuation<String, Error>) in
            replyWait = c
            start()
            DispatchQueue.main.asyncAfter(deadline: .now() + timeout) { [weak self] in
                guard let self, self.token == mine, let c = self.replyWait else { return }
                self.replyWait = nil
                c.resume(throwing: GattError.timeout("reply"))
            }
        }
    }

    private func resume(
        _ slot: ReferenceWritableKeyPath<GattTransport, CheckedContinuation<Void, Error>?>,
        _ error: Error?
    ) {
        guard let c = self[keyPath: slot] else { return }
        self[keyPath: slot] = nil
        if let error { c.resume(throwing: error) } else { c.resume() }
    }

    private func failAll(_ error: Error) {
        resume(\.connectWait, error)
        resume(\.stepWait, error)
        if let c = replyWait {
            replyWait = nil
            c.resume(throwing: error)
        }
    }

    /// Theo bảng UUID đã biết trước; không có thì service không chuẩn đầu tiên có cả đặc
    /// tính ghi lẫn notify. nil = lớp 2 thất bại.
    static func pick(_ services: [CBService]) -> (CBCharacteristic, CBCharacteristic)? {
        for k in ObdUuids.known {
            guard let s = services.first(where: { $0.uuid == k.service }) else { continue }
            let chars = s.characteristics ?? []
            if let w = chars.first(where: { $0.uuid == k.write && canWrite($0) }),
                let n = chars.first(where: { $0.uuid == k.notify && canNotify($0) })
            {
                return (w, n)
            }
        }
        for s in services where !ObdUuids.standardServices.contains(s.uuid) {
            let chars = s.characteristics ?? []
            if let w = chars.first(where: canWrite), let n = chars.first(where: canNotify) {
                return (w, n)
            }
        }
        return nil
    }

    private static func canWrite(_ c: CBCharacteristic) -> Bool {
        c.properties.contains(.write) || c.properties.contains(.writeWithoutResponse)
    }

    private static func canNotify(_ c: CBCharacteristic) -> Bool {
        c.properties.contains(.notify) || c.properties.contains(.indicate)
    }
}

/// Khoá async một-người-một-lúc trên main. Không dùng `actor`: actor cho chạy xen kẽ qua
/// mỗi `await` (reentrant) → hai lệnh vẫn có thể chồng nhau.
@MainActor
final class AsyncGate {
    private var busy = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    nonisolated init() {}

    func run<T>(_ body: () async throws -> T) async throws -> T {
        if busy {
            await withCheckedContinuation { waiters.append($0) }
        } else {
            busy = true
        }
        defer {
            if waiters.isEmpty { busy = false } else { waiters.removeFirst().resume() }
        }
        return try await body()
    }
}
