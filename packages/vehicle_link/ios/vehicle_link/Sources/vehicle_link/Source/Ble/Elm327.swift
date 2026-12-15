import Foundation

/// Kênh hỏi–đáp với ELM327 (bản Swift của `ObdTransport.kt`). Tách khỏi `GattTransport`
/// để `Elm327` thử được bằng transport giả.
protocol ObdTransport: AnyObject {
    /// Gửi [cmd] (không kèm "\r"), trả trả lời đã bỏ '>'. Một lệnh một lúc.
    /// Hết giờ → `ObdTimeoutError`; mất kết nối → lỗi khác.
    /// `@MainActor`: transport thật giữ state trên main (callback CoreBluetooth ở main).
    @MainActor
    func send(_ cmd: String, timeout: TimeInterval) async throws -> String
}

extension ObdTransport {
    @MainActor
    func send(_ cmd: String) async throws -> String {
        try await send(cmd, timeout: Elm327.defaultTimeout)
    }
}

struct ObdTimeoutError: Error, CustomStringConvertible {
    let command: String
    var description: String { "ELM327 không trả lời lệnh \(command)" }
}

/// Khởi tạo ELM327 + đọc một lần. Kiểm lớp 3 (có phải ELM327) và lớp 4 (xe có trả lời);
/// lớp 2 ở `GattTransport.open`. Cùng hành vi với `Elm327.kt`.
enum Elm327 {
    static let defaultTimeout: TimeInterval = 2
    static let resetTimeout: TimeInterval = 3
    /// Lệnh đầu sau `ATSP0`: ELM dò giao thức (`SEARCHING...`).
    static let firstQueryTimeout: TimeInterval = 6

    struct Setup: Equatable {
        let pids: Set<Int>
        let can: Bool
    }

    /// Lỗi: `ErrorCode.deviceIncompatible`, `ErrorCode.vehicleNotResponding`.
    static func initialize(_ t: ObdTransport) async throws -> Setup {
        let id: String
        do {
            id = try await t.send("ATZ", timeout: resetTimeout)
        } catch is ObdTimeoutError {
            throw incompatible("Thiết bị không trả lời lệnh ATZ")
        }
        // Không tin số phiên bản (clone ghi v2.1 nhưng thiếu lệnh) – chỉ cần có "ELM327".
        guard id.uppercased().contains("ELM327") else { throw incompatible("Không phải ELM327: \(id)") }

        for cmd in ["ATE0", "ATL0", "ATS0", "ATH0", "ATSP0"] { _ = try await t.send(cmd) }

        let r: String
        do {
            r = try await t.send("0100", timeout: firstQueryTimeout)
        } catch is ObdTimeoutError {
            throw notResponding("Xe không trả lời 0100")
        }
        guard let pids = ObdDecoder.supportedPids(r) else { throw notResponding("0100: \(r)") }
        guard pids.contains(0x0D) || pids.contains(0x0C) else {
            throw notResponding("Xe không hỗ trợ tốc độ lẫn vòng tua")
        }
        let can = ObdDecoder.isCan(try await t.send("ATDPN"))
        return Setup(pids: pids, can: can)
    }

    /// VIN qua `0902`; không hỗ trợ / hết giờ → nil.
    static func readVin(_ t: ObdTransport) async throws -> String? {
        do {
            return ObdDecoder.vin(try await t.send("0902", timeout: 4))
        } catch is ObdTimeoutError {
            return nil
        }
    }

    /// Mode 03. Lỗi đọc → nil (giữ danh sách cũ); không có mã → rỗng.
    static func readDtcs(_ t: ObdTransport, can: Bool) async throws -> [String]? {
        do {
            return ObdDecoder.dtcs(try await t.send("03", timeout: 4), can: can)
        } catch is ObdTimeoutError {
            return nil
        }
    }

    private static func incompatible(_ detail: String) -> PigeonError {
        PigeonError(code: ErrorCode.deviceIncompatible, message: "Thiết bị không phải bộ đọc OBD", details: detail)
    }

    private static func notResponding(_ detail: String) -> PigeonError {
        PigeonError(code: ErrorCode.vehicleNotResponding, message: "Xe không trả lời", details: detail)
    }
}
