//
// Created by Văn Toàn on 11/12/26.
//

import CoreBluetooth

/// Quét BLE, gộp theo id, phát **cả danh sách** tối đa 1 lần / giây – cùng hành vi với
/// `BleScanner.kt`. Chạy trên main (Timer + delegate của `BleCentral` đều ở main).
final class BleScanner {
    private struct Seen {
        let device: BleDevice
        let at: TimeInterval
    }

    private static let emitInterval: TimeInterval = 1
    private static let staleAfter: TimeInterval = 10

    private let emit: ([BleDevice]) -> Void
    private var found: [String: Seen] = [:]
    private var timer: Timer?
    private var deadline: TimeInterval = 0

    init(emit: @escaping ([BleDevice]) -> Void) {
        self.emit = emit
    }

    /// Quét lại từ đầu trong [timeout] giây. Gọi khi Bluetooth đã bật (plugin kiểm trước).
    func start(timeout: TimeInterval) {
        stop()
        found.removeAll()
        let central = BleCentral.shared
        central.scanner = self
        // AllowDuplicates: nhận mọi gói quảng bá → RSSI cập nhật liên tục (tốn pin hơn → có hạn giờ).
        central.manager.scanForPeripherals(
            withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
        emitNow()  // xoá danh sách cũ bên Dart ngay
        deadline = ProcessInfo.processInfo.systemUptime + timeout
        timer = Timer.scheduledTimer(withTimeInterval: Self.emitInterval, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        let central = BleCentral.shared
        if central.scanner === self { central.scanner = nil }
        if central.isCreated, central.manager.isScanning { central.manager.stopScan() }
    }

    func didDiscover(_ p: CBPeripheral, advertisementData: [String: Any], rssi: Int) {
        let id = p.identifier.uuidString
        // Tên trong gói quảng bá mới nhất; peripheral.name bị iOS cache (có thể là tên cũ).
        let name = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? p.name
        let uuids = advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] ?? []
        // 127 = iOS không đo được RSSI gói này → giữ số cũ.
        let strength = rssi == 127 ? (found[id]?.device.rssi ?? -100) : Int64(rssi)
        found[id] = Seen(
            device: BleDevice(
                id: id, name: name, rssi: strength,
                likelyObd: ObdUuids.isLikelyObd(serviceUuids: uuids, name: name)),
            at: ProcessInfo.processInfo.systemUptime)
    }

    private func tick() {
        emitNow()
        if ProcessInfo.processInfo.systemUptime >= deadline { stop() }
    }

    private func emitNow() {
        let now = ProcessInfo.processInfo.systemUptime
        found = found.filter { now - $0.value.at <= Self.staleAfter }
        emit(
            found.values.map(\.device).sorted { a, b in
                if a.likelyObd != b.likelyObd { return a.likelyObd }
                if a.rssi != b.rssi { return a.rssi > b.rssi }
                return a.id < b.id
            })
    }
}

/// Đẩy danh sách thiết bị lên Dart. Không có người nghe → bỏ.
final class BleDevicesStreamHandler: StreamBleDevicesStreamHandler {
    private var sink: PigeonEventSink<[BleDevice]>?

    override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<[BleDevice]>) {
        self.sink = sink
    }

    override func onCancel(withArguments arguments: Any?) {
        sink = nil
    }

    /// Gọi trên main thread.
    func send(_ devices: [BleDevice]) {
        sink?.success(devices)
    }
}
