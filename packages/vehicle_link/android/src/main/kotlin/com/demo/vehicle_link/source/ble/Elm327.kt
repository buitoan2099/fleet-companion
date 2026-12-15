package com.demo.vehicle_link.source.ble

import com.demo.vehicle_link.ErrorCode
import com.demo.vehicle_link.FlutterError

/**
 * Khởi tạo bộ đọc ELM327 và đọc các giá trị một lần. Kiểm thiết bị lớp 3 (có phải ELM327)
 * và lớp 4 (xe có trả lời) – lớp 2 (cặp đặc tính ghi + notify) ở [GattTransport.open].
 */
object Elm327 {
    const val RESET_TIMEOUT_MS = 3_000L

    /** Lệnh đầu sau `ATSP0`: ELM dò giao thức (`SEARCHING...`) – có xe mất tới ~5 s. */
    const val FIRST_QUERY_TIMEOUT_MS = 6_000L

    /** Kết quả khởi tạo: PID xe hỗ trợ (01..20) + xe có dùng CAN (ảnh hưởng giải mã DTC). */
    data class Setup(val pids: Set<Int>, val can: Boolean)

    /**
     * ATZ → có "ELM327"? (lớp 3) → tắt echo / xuống dòng / khoảng trắng / header, tự dò
     * giao thức → `0100` có bảng PID, có tốc độ hoặc vòng tua (lớp 4).
     * Lỗi: [ErrorCode.DEVICE_INCOMPATIBLE], [ErrorCode.VEHICLE_NOT_RESPONDING].
     */
    suspend fun init(t: ObdTransport): Setup {
        val id = try {
            t.send("ATZ", RESET_TIMEOUT_MS)
        } catch (e: ObdTimeoutException) {
            throw incompatible("Thiết bị không trả lời lệnh ATZ")
        }
        // Không tin số phiên bản (clone ghi v2.1 nhưng thiếu lệnh) – chỉ cần có "ELM327".
        if (!id.uppercase().contains("ELM327")) throw incompatible("Không phải ELM327: $id")

        for (cmd in listOf("ATE0", "ATL0", "ATS0", "ATH0", "ATSP0")) t.send(cmd)

        val r = try {
            t.send("0100", FIRST_QUERY_TIMEOUT_MS)
        } catch (e: ObdTimeoutException) {
            throw notResponding("Xe không trả lời 0100")
        }
        val pids = ObdDecoder.supportedPids(r) ?: throw notResponding("0100: $r")
        if (0x0D !in pids && 0x0C !in pids) throw notResponding("Xe không hỗ trợ tốc độ lẫn vòng tua")

        val can = ObdDecoder.isCan(t.send("ATDPN"))
        return Setup(pids, can)
    }

    /** VIN qua `0902`; xe không hỗ trợ / lỗi → null (không chặn kết nối). */
    suspend fun readVin(t: ObdTransport): String? =
        try {
            ObdDecoder.vin(t.send("0902", 4_000))
        } catch (e: ObdTimeoutException) {
            null
        }

    /** Mode 03. Lỗi đọc → null (giữ danh sách cũ), không có mã → rỗng. */
    suspend fun readDtcs(t: ObdTransport, can: Boolean): List<String>? =
        try {
            ObdDecoder.dtcs(t.send("03", 4_000), can)
        } catch (e: ObdTimeoutException) {
            null
        }

    private fun incompatible(detail: String) =
        FlutterError(ErrorCode.DEVICE_INCOMPATIBLE, "Thiết bị không phải bộ đọc OBD", detail)

    private fun notResponding(detail: String) =
        FlutterError(ErrorCode.VEHICLE_NOT_RESPONDING, "Xe không trả lời", detail)
}
