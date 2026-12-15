//
// Created by Văn Toàn on 10/12/26.
//

import CoreBluetooth

/// Giữ **một** `CBCentralManager` cho cả quét lẫn kết nối:
/// - iOS chỉ cho `connect` một `CBPeripheral` bằng đúng manager đã quét ra nó.
/// - Tạo manager mới = chờ lại callback trạng thái (và lần đầu hiện hộp thoại quyền).
///
/// Delegate chỉ có một → chuyển sự kiện quét cho `BleScanner`, sự kiện kết nối cho
/// `GattTransport` theo `peripheral.identifier`. Mọi thứ chạy trên main (queue: .main).
final class BleCentral: NSObject, CBCentralManagerDelegate {
    static let shared = BleCentral()

    private var created: CBCentralManager?
    private var stateWaiters: [CheckedContinuation<CBManagerState, Never>] = []

    /// Bộ quét đang nhận kết quả (nil = không quét).
    weak var scanner: BleScanner?
    /// Transport đang kết nối / đã kết nối, theo id thiết bị.
    private var links: [UUID: GattTransport] = [:]
    /// Thiết bị thấy khi quét: phải giữ tham chiếu `CBPeripheral` để `connect` sau đó.
    private var peripherals: [UUID: CBPeripheral] = [:]

    /// Tạo lười: tạo manager = hiện hộp thoại quyền (nếu chưa hỏi) → chỉ tạo khi người
    /// dùng vào tab Bluetooth, không tạo lúc mở app.
    var manager: CBCentralManager {
        if let m = created { return m }
        let m = CBCentralManager(delegate: self, queue: .main)
        created = m
        return m
    }

    var isCreated: Bool { created != nil }

    // MARK: - Trạng thái + quyền

    /// Trạng thái thật: ngay sau khi tạo manager là `.unknown`, phải chờ callback đầu tiên.
    @MainActor
    func currentState() async -> CBManagerState {
        let s = manager.state
        if s != .unknown { return s }
        return await withCheckedContinuation { stateWaiters.append($0) }
    }

    /// Không tạo manager khi chưa hỏi quyền (tránh hiện hộp thoại chỉ vì đọc trạng thái):
    /// chưa hỏi / bị từ chối → `.unauthorized`; Dart gọi `requestBluetoothPermission`.
    @MainActor
    func bluetoothState() async -> BluetoothState {
        guard CBManager.authorization == .allowedAlways else { return .unauthorized }
        return Self.map(await currentState())
    }

    /// Chưa hỏi → tạo manager (hệ thống hiện hộp thoại), chờ trả lời. Đã từ chối thì iOS
    /// không hỏi lại → `false`, Dart mở Cài đặt.
    @MainActor
    func requestPermission() async -> Bool {
        if CBManager.authorization == .notDetermined {
            _ = await currentState()
        }
        return CBManager.authorization == .allowedAlways
    }

    static func map(_ s: CBManagerState) -> BluetoothState {
        switch s {
        case .poweredOn: return .on
        case .unauthorized: return .unauthorized
        case .unsupported: return .unsupported
        case .poweredOff, .resetting, .unknown: return .off
        @unknown default: return .off
        }
    }

    // MARK: - Thiết bị + kết nối

    func remember(_ p: CBPeripheral) {
        peripherals[p.identifier] = p
    }

    /// Thiết bị theo id: đã thấy khi quét, hoặc hệ thống còn nhớ ("thiết bị đã dùng").
    func peripheral(id: String) -> CBPeripheral? {
        guard let uuid = UUID(uuidString: id) else { return nil }
        if let p = peripherals[uuid] { return p }
        return manager.retrievePeripherals(withIdentifiers: [uuid]).first
    }

    func register(_ t: GattTransport) {
        links[t.peripheral.identifier] = t
    }

    func unregister(_ t: GattTransport) {
        if links[t.peripheral.identifier] === t { links[t.peripheral.identifier] = nil }
    }

    // MARK: - CBCentralManagerDelegate

    // state chỉ đúng sau callback đầu tiên → chờ nó trước khi quét
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        stateWaiters.forEach { $0.resume(returning: central.state) }
        stateWaiters.removeAll()
        // Tắt Bluetooth: iOS ngắt mọi kết nối mà KHÔNG gọi didDisconnectPeripheral.
        if central.state != .poweredOn {
            for t in links.values { t.didDisconnect(error: nil) }
        }
    }

    func centralManager(
        _ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any], rssi RSSI: NSNumber
    ) {
        remember(peripheral)
        scanner?.didDiscover(peripheral, advertisementData: advertisementData, rssi: RSSI.intValue)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        links[peripheral.identifier]?.didConnect()
    }

    func centralManager(
        _ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?
    ) {
        links[peripheral.identifier]?.didFailToConnect(error: error)
    }

    func centralManager(
        _ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?
    ) {
        links[peripheral.identifier]?.didDisconnect(error: error)
    }
}
