package com.demo.vehicle_link.source.ble

/**
 * Giải mã trả lời ELM327 (chuẩn SAE J1979). Thuần Kotlin, không I/O → unit test được.
 *
 * Mọi hàm nhận nguyên văn trả lời (đã bỏ dấu nhắc '>'), chịu được: có / không khoảng
 * trắng (ATS0 / ATS1), dòng `SEARCHING...`, tiền tố frame `0:` `1:` của trả lời nhiều frame.
 * Trả lời lỗi (`NO DATA`, `?`, `STOPPED`, `CAN ERROR`, `UNABLE TO CONNECT`…) → `null`.
 */
object ObdDecoder {

    /** PID 0D – km/h = A. */
    fun speedKmh(raw: String): Double? = data(raw, 0x0D, 1)?.let { it[0].toDouble() }

    /** PID 0C – rpm = (256·A + B) / 4. */
    fun rpm(raw: String): Long? = data(raw, 0x0C, 2)?.let { (it[0] * 256L + it[1]) / 4 }

    /** PID 2F – % = A · 100 / 255. */
    fun fuelPercent(raw: String): Double? = data(raw, 0x2F, 1)?.let { it[0] * 100.0 / 255 }

    /** PID 05 – °C = A − 40. */
    fun coolantC(raw: String): Double? = data(raw, 0x05, 1)?.let { it[0] - 40.0 }

    /**
     * PID 00 – bitmask 4 byte của PID 01..20: PID n hỗ trợ nếu bit `0x80 >> ((n−1) % 8)`
     * của byte `(n−1) / 8` bật. Nhiều ECU trả nhiều dòng → gộp (OR). Không đọc được → null.
     */
    fun supportedPids(raw: String): Set<Int>? {
        val masks = lines(raw).filter { it.startsWith("4100") && it.length >= 12 }
        if (masks.isEmpty()) return null
        val result = sortedSetOf<Int>()
        for (line in masks) {
            val bytes = hexBytes(line.substring(4, 12)) ?: continue
            for (n in 1..32) {
                val byte = bytes[(n - 1) / 8]
                if (byte and (0x80 shr ((n - 1) % 8)) != 0) result.add(n)
            }
        }
        return result
    }

    /**
     * `ATDPN` → xe dùng CAN? Trả lời `A6` (A = tự dò) hoặc `6`; giao thức 6–9 (và A–C
     * – CAN người dùng định nghĩa) là CAN.
     */
    fun isCan(dpnRaw: String): Boolean {
        val line = lines(dpnRaw).firstOrNull() ?: return false
        // "A6": A = giao thức do tự dò mà có; "6": đặt cứng. Một ký tự "A" là giao thức A.
        val code = if (line.length == 2 && line[0] == 'A') line.substring(1) else line
        return code in setOf("6", "7", "8", "9", "A", "B", "C")
    }

    /**
     * Mode 03 – mã lỗi DTC. Mỗi mã 2 byte: 2 bit đầu byte A = chữ cái (P C B U), 2 bit tiếp
     * = chữ số đầu, 3 nibble còn lại giữ nguyên. `0000` = đệm, bỏ.
     * CAN: sau `43` có 1 byte đếm số mã → bỏ. Xe cũ: không có byte đếm.
     * `NO DATA` (không có mã) → danh sách rỗng; trả lời hỏng → null.
     */
    fun dtcs(raw: String, can: Boolean): List<String>? {
        val all = lines(raw)
        if (all.any { it == "NODATA" }) return emptyList()
        val frames = all.filter { it.startsWith("43") }
        if (frames.isEmpty()) return null
        val codes = mutableListOf<String>()
        for (frame in frames) {
            var hex = frame.removePrefix("43")
            if (can && hex.length >= 2) hex = hex.substring(2)
            var i = 0
            while (i + 4 <= hex.length) {
                decodeDtc(hex.substring(i, i + 4))?.let { if (it !in codes) codes.add(it) }
                i += 4
            }
        }
        return codes
    }

    /** "0301" → "P0301"; "0000" / không phải hex → null. */
    internal fun decodeDtc(hex4: String): String? {
        val v = hex4.toIntOrNull(16) ?: return null
        if (v == 0) return null
        val letter = "PCBU"[(v shr 14) and 0x3]
        val first = (v shr 12) and 0x3
        return "$letter$first${"%03X".format(v and 0xFFF)}"
    }

    /**
     * Mode 09 PID 02 – VIN 17 ký tự ASCII sau `4902` (+ 1 byte số thứ tự `01`).
     * CAN nhiều frame (`014` / `0:` / `1:` / `2:`): bỏ tiền tố, nối lại. Xe cũ: mỗi dòng
     * `4902` + số thứ tự + 4 byte. Không đủ 17 ký tự in được → null.
     */
    fun vin(raw: String): String? {
        val all = lines(raw)
        val start = all.indexOfFirst { it.contains("4902") }
        if (start < 0) return null
        val text = StringBuilder()
        if (all[start].startsWith("4902") && all.count { it.startsWith("4902") } > 1) {
            // Không CAN: mỗi dòng "4902" + seq (1 byte) + dữ liệu.
            for (line in all.filter { it.startsWith("4902") }) {
                hexBytes(line.drop(6))?.forEach { text.append(it.toChar()) }
            }
        } else {
            val joined = all.drop(start).joinToString("")
            val i = joined.indexOf("4902")
            hexBytes(joined.substring(i + 6))?.forEach { text.append(it.toChar()) }
        }
        val printable = text.filter { it in '0'..'9' || it in 'A'..'Z' }
        return if (printable.length >= 17) printable.takeLast(17).toString() else null
    }

    /** Tìm dòng bắt đầu "41<pid>", trả [n] byte dữ liệu sau đó. */
    private fun data(raw: String, pid: Int, n: Int): IntArray? {
        val prefix = "41%02X".format(pid)
        val line = lines(raw).firstOrNull { it.startsWith(prefix) } ?: return null
        val hex = line.removePrefix(prefix)
        if (hex.length < n * 2) return null
        return hexBytes(hex.substring(0, n * 2))
    }

    /** Tách dòng, viết hoa, bỏ khoảng trắng và tiền tố frame `n:`. */
    internal fun lines(raw: String): List<String> =
        raw.uppercase()
            .split('\r', '\n')
            .map { it.replace(" ", "").trim() }
            .map { line -> if (line.length > 2 && line[1] == ':') line.substring(2) else line }
            .filter { it.isNotEmpty() && it != ">" }

    private fun hexBytes(hex: String): IntArray? {
        val even = hex.length - hex.length % 2
        if (even == 0) return null
        return try {
            IntArray(even / 2) { hex.substring(it * 2, it * 2 + 2).toInt(16) }
        } catch (e: NumberFormatException) {
            null
        }
    }
}
