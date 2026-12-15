import Foundation

/// Giải mã trả lời ELM327 (SAE J1979) – bản Swift của `ObdDecoder.kt`, cùng hành vi.
/// Thuần Foundation, không I/O.
///
/// Mọi hàm nhận nguyên văn trả lời (đã bỏ '>'), chịu được: có / không khoảng trắng,
/// dòng `SEARCHING...`, tiền tố frame `0:` `1:`. Trả lời lỗi (`NO DATA`, `?`, `STOPPED`…) → nil.
enum ObdDecoder {

    /// PID 0D – km/h = A.
    static func speedKmh(_ raw: String) -> Double? {
        data(raw, pid: 0x0D, count: 1).map { Double($0[0]) }
    }

    /// PID 0C – rpm = (256·A + B) / 4.
    static func rpm(_ raw: String) -> Int64? {
        data(raw, pid: 0x0C, count: 2).map { (Int64($0[0]) * 256 + Int64($0[1])) / 4 }
    }

    /// PID 2F – % = A · 100 / 255.
    static func fuelPercent(_ raw: String) -> Double? {
        data(raw, pid: 0x2F, count: 1).map { Double($0[0]) * 100.0 / 255.0 }
    }

    /// PID 05 – °C = A − 40.
    static func coolantC(_ raw: String) -> Double? {
        data(raw, pid: 0x05, count: 1).map { Double($0[0]) - 40.0 }
    }

    /// PID 00 – bitmask PID 01..20; nhiều ECU → gộp (OR). Không đọc được → nil.
    static func supportedPids(_ raw: String) -> Set<Int>? {
        let masks = lines(raw).filter { $0.hasPrefix("4100") && $0.count >= 12 }
        if masks.isEmpty { return nil }
        var result = Set<Int>()
        for line in masks {
            let hex = String(line.dropFirst(4).prefix(8))
            guard let bytes = hexBytes(hex) else { continue }
            for n in 1...32 where bytes[(n - 1) / 8] & (0x80 >> ((n - 1) % 8)) != 0 {
                result.insert(n)
            }
        }
        return result
    }

    /// `ATDPN` → xe dùng CAN? ("A6" = tự dò ra giao thức 6; "6" = đặt cứng; 6–9, A–C là CAN.)
    static func isCan(_ dpnRaw: String) -> Bool {
        guard let line = lines(dpnRaw).first else { return false }
        let code = (line.count == 2 && line.hasPrefix("A")) ? String(line.dropFirst()) : line
        return ["6", "7", "8", "9", "A", "B", "C"].contains(code)
    }

    /// Mode 03 – mã DTC. CAN: bỏ 1 byte đếm sau `43`. `NO DATA` → rỗng; trả lời hỏng → nil.
    static func dtcs(_ raw: String, can: Bool) -> [String]? {
        let all = lines(raw)
        if all.contains("NODATA") { return [] }
        let frames = all.filter { $0.hasPrefix("43") }
        if frames.isEmpty { return nil }
        var codes: [String] = []
        for frame in frames {
            var hex = Array(frame.dropFirst(2))
            if can && hex.count >= 2 { hex.removeFirst(2) }
            var i = 0
            while i + 4 <= hex.count {
                if let code = decodeDtc(String(hex[i..<i + 4])), !codes.contains(code) {
                    codes.append(code)
                }
                i += 4
            }
        }
        return codes
    }

    /// "0301" → "P0301"; "0000" / không phải hex → nil.
    static func decodeDtc(_ hex4: String) -> String? {
        guard let v = Int(hex4, radix: 16), v != 0 else { return nil }
        let letters: [Character] = ["P", "C", "B", "U"]
        let letter = letters[(v >> 14) & 0x3]
        let first = (v >> 12) & 0x3
        return "\(letter)\(first)\(String(format: "%03X", v & 0xFFF))"
    }

    /// Mode 09 PID 02 – VIN 17 ký tự. Không đủ → nil.
    static func vin(_ raw: String) -> String? {
        let all = lines(raw)
        guard let start = all.firstIndex(where: { $0.contains("4902") }) else { return nil }
        var text = ""
        let vinLines = all.filter { $0.hasPrefix("4902") }
        if all[start].hasPrefix("4902") && vinLines.count > 1 {
            // Không CAN: mỗi dòng "4902" + seq (1 byte) + dữ liệu.
            for line in vinLines {
                hexBytes(String(line.dropFirst(6)))?.forEach { text.append(Character(UnicodeScalar($0))) }
            }
        } else {
            let joined = all[start...].joined()
            guard let r = joined.range(of: "4902") else { return nil }
            let after = joined[r.upperBound...].dropFirst(2)
            hexBytes(String(after))?.forEach { text.append(Character(UnicodeScalar($0))) }
        }
        let printable = text.filter { ("0"..."9").contains($0) || ("A"..."Z").contains($0) }
        return printable.count >= 17 ? String(printable.suffix(17)) : nil
    }

    // MARK: - nội bộ

    private static func data(_ raw: String, pid: Int, count: Int) -> [UInt8]? {
        let prefix = String(format: "41%02X", pid)
        guard let line = lines(raw).first(where: { $0.hasPrefix(prefix) }) else { return nil }
        let hex = String(line.dropFirst(prefix.count))
        guard hex.count >= count * 2 else { return nil }
        return hexBytes(String(hex.prefix(count * 2)))
    }

    /// Tách dòng, viết hoa, bỏ khoảng trắng và tiền tố frame `n:`.
    static func lines(_ raw: String) -> [String] {
        raw.uppercased()
            .components(separatedBy: CharacterSet(charactersIn: "\r\n"))
            .map { $0.replacingOccurrences(of: " ", with: "").trimmingCharacters(in: .whitespaces) }
            .map { line -> String in
                let chars = Array(line)
                return chars.count > 2 && chars[1] == ":" ? String(chars[2...]) : line
            }
            .filter { !$0.isEmpty && $0 != ">" }
    }

    private static func hexBytes(_ hex: String) -> [UInt8]? {
        let chars = Array(hex)
        let even = chars.count - chars.count % 2
        if even == 0 { return nil }
        var out: [UInt8] = []
        var i = 0
        while i < even {
            guard let b = UInt8(String(chars[i..<i + 2]), radix: 16) else { return nil }
            out.append(b)
            i += 2
        }
        return out
    }
}
