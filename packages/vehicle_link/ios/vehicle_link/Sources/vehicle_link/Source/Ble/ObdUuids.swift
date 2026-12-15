import CoreBluetooth

/// UUID / tên hay gặp của bộ đọc OBD BLE – cùng bảng với `ObdUuids.kt`.
enum ObdUuids {
    struct Channel {
        let service: CBUUID
        let write: CBUUID
        let notify: CBUUID
    }

    static let known: [Channel] = [
        Channel(service: CBUUID(string: "FFF0"), write: CBUUID(string: "FFF2"), notify: CBUUID(string: "FFF1")), // Vgate, clone
        Channel(service: CBUUID(string: "FFE0"), write: CBUUID(string: "FFE1"), notify: CBUUID(string: "FFE1")), // HM-10
        Channel(service: CBUUID(string: "18F0"), write: CBUUID(string: "2AF1"), notify: CBUUID(string: "2AF0")), // OBDLink CX…
    ]

    static let services: Set<CBUUID> = Set(known.map(\.service))

    /// GAP, GATT, Device Information, Battery – không phải kênh dữ liệu.
    static let standardServices: Set<CBUUID> = Set(["1800", "1801", "180A", "180F"].map { CBUUID(string: $0) })

    private static let nameHints = ["OBD", "ELM", "V-LINK", "VLINK", "ICAR", "VGATE", "VEEPEAK"]

    static func nameHint(_ name: String?) -> Bool {
        guard let upper = name?.uppercased() else { return false }
        return nameHints.contains { upper.contains($0) }
    }

    static func isLikelyObd(serviceUuids: [CBUUID], name: String?) -> Bool {
        serviceUuids.contains { services.contains($0) } || nameHint(name)
    }
}
