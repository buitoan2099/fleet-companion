package com.demo.vehicle_link.source.ble

import java.io.IOException

/**
 * Kênh hỏi–đáp với ELM327: gửi một lệnh, chờ trả lời tới dấu nhắc '>'.
 * Tách khỏi [GattTransport] để [Elm327] test được bằng transport giả (không cần BLE).
 */
interface ObdTransport {
    /**
     * Gửi [cmd] (không kèm '\r'), trả nguyên văn trả lời đã bỏ '>' và khoảng trắng hai đầu.
     * Một lệnh một lúc. Hết [timeoutMs] → [ObdTimeoutException]; mất kết nối → [IOException].
     */
    suspend fun send(cmd: String, timeoutMs: Long = DEFAULT_TIMEOUT_MS): String

    companion object {
        const val DEFAULT_TIMEOUT_MS = 2_000L
    }
}

/**
 * Lệnh không có trả lời trong thời hạn. Không dùng `TimeoutCancellationException` của
 * `withTimeout`: nó là `CancellationException` → bị coi là "huỷ", lọt qua mọi `catch`
 * phân loại lỗi.
 */
class ObdTimeoutException(cmd: String) : IOException("ELM327 không trả lời lệnh $cmd")
