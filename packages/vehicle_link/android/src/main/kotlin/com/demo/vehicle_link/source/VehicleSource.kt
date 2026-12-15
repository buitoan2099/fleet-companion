package com.demo.vehicle_link.source

import com.demo.vehicle_link.DrivingScenario
import com.demo.vehicle_link.TelemetrySnapshot
import com.demo.vehicle_link.VehicleInfo

interface VehicleSource {
    val isConnected: Boolean
    val info: VehicleInfo

    /**
     * Nguồn tự đổi trạng thái sau khi đã kết nối (BLE rớt → "lost", tự nối lại →
     * "reconnected"). Gọi trên main. Plugin gán trước [connect], gỡ trước [disconnect].
     */
    var onConnectionChanged: ((connected: Boolean, reason: String?) -> Unit)?

    /** `suspend`: kết nối BLE nhiều bước, mỗi lớp có lỗi riêng (FlutterError). */
    suspend fun connect(scenario: DrivingScenario)
    fun disconnect()

    /** Bản mới nhất, không I/O – gọi mỗi tick của TelemetryStreamHandler. */
    fun snapshot(): TelemetrySnapshot
}
