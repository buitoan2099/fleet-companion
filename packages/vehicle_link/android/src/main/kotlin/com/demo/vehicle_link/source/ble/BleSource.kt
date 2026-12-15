package com.demo.vehicle_link.source.ble

import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.os.SystemClock
import android.util.Log
import com.demo.vehicle_link.DrivingScenario
import com.demo.vehicle_link.ErrorCode
import com.demo.vehicle_link.FlutterError
import com.demo.vehicle_link.TelemetrySnapshot
import com.demo.vehicle_link.VehicleInfo
import com.demo.vehicle_link.source.VehicleSource
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import java.io.IOException

/**
 * Xe thật qua bộ đọc ELM327 BLE.
 *
 * Vòng đọc riêng ([poll]) chạy theo tốc độ BLE, ghi bản mới nhất vào [latest]; [snapshot]
 * chỉ trả bản đó (không I/O) → `TelemetryStreamHandler` giữ nhịp 200 ms đều như simulator,
 * không phụ thuộc BLE nhanh hay chậm.
 *
 * Mất kết nối sau khi đã nối được → báo "lost", tự nối lại với backoff 1, 2, 4… ≤ 30 s;
 * được → "reconnected". Không tự nối lại khi người dùng bấm Ngắt ([disconnect]).
 *
 * Mọi state đổi trên [scope] (Main); callback GATT (Binder thread) chỉ `launch` vào đây.
 */
@SuppressLint("MissingPermission") // plugin kiểm BLUETOOTH_CONNECT trước khi tạo
class BleSource(
    private val device: BluetoothDevice,
    private val transport: GattTransport,
    private val scope: CoroutineScope,
) : VehicleSource {

    @Volatile private var latest: TelemetrySnapshot? = null
    private var pollJob: Job? = null
    private var reconnectJob: Job? = null
    private var closedByUser = false

    override var isConnected = false
        private set

    // OBD không có biển số / dung tích bình → mặc định (nhập ở Cài đặt – làm sau).
    override var info = VehicleInfo(
        vin = UNKNOWN,
        model = safeName() ?: "OBD-II",
        plate = UNKNOWN,
        fuelCapacityL = DEFAULT_TANK_L,
    )
        private set

    override var onConnectionChanged: ((Boolean, String?) -> Unit)? = null

    /** `scenario` bỏ qua (chỉ simulator dùng). Lỗi: CONNECT_FAILED, DEVICE_INCOMPATIBLE,
     *  VEHICLE_NOT_RESPONDING. */
    override suspend fun connect(scenario: DrivingScenario) {
        closedByUser = false
        open()
    }

    override fun disconnect() {
        closedByUser = true
        reconnectJob?.cancel()
        reconnectJob = null
        pollJob?.cancel()
        pollJob = null
        transport.onLost = null
        transport.close()
        isConnected = false
    }

    // Chưa đọc xong lượt đầu → mọi số null (Bảng ĐK hiện "–").
    override fun snapshot(): TelemetrySnapshot =
        latest ?: TelemetrySnapshot(dtcCodes = emptyList(), timestampMs = System.currentTimeMillis())

    // ---------- nội bộ ----------

    /** Lớp 2 (GATT) → lớp 3, 4 (ELM327) → đọc VIN một lần → bắt đầu vòng đọc. */
    private suspend fun open() {
        transport.onLost = { scope.launch { handleLost() } }
        transport.open(device)
        val setup = try {
            Elm327.init(transport)
        } catch (e: FlutterError) {
            transport.close()
            throw e
        } catch (e: IOException) {
            // Rớt giữa chừng lúc khởi tạo.
            transport.close()
            throw FlutterError(ErrorCode.CONNECT_FAILED, e.message, null)
        }
        if (info.vin == UNKNOWN) {
            val vin = try {
                Elm327.readVin(transport)
            } catch (e: IOException) {
                null
            }
            if (vin != null) info = info.copy(vin = vin)
        }
        isConnected = true
        pollJob = scope.launch { poll(setup) }
    }

    /**
     * Mỗi lượt: tốc độ + vòng tua. Mỗi 5 s: nhiên liệu + nước làm mát. Mỗi 30 s: DTC.
     * PID xe không hỗ trợ → không hỏi, giá trị gửi null. Một lệnh hết giờ → giữ số cũ,
     * đọc tiếp; lỗi I/O khác = mất kết nối → thoát (onLost lo phần còn lại).
     */
    private suspend fun poll(setup: Elm327.Setup) {
        var speed: Double? = null
        var rpm: Long? = null
        var fuel: Double? = null
        var coolant: Double? = null
        var dtc = emptyList<String>()
        var slowAt = 0L
        var dtcAt = 0L
        try {
            while (currentCoroutineContext().isActive) {
                if (0x0D in setup.pids) query("010D")?.let { speed = ObdDecoder.speedKmh(it) }
                if (0x0C in setup.pids) query("010C")?.let { rpm = ObdDecoder.rpm(it) }
                val now = SystemClock.elapsedRealtime()
                if (now >= slowAt) {
                    if (0x2F in setup.pids) query("012F")?.let { fuel = ObdDecoder.fuelPercent(it) }
                    if (0x05 in setup.pids) query("0105")?.let { coolant = ObdDecoder.coolantC(it) }
                    slowAt = now + SLOW_PERIOD_MS
                }
                if (now >= dtcAt) {
                    Elm327.readDtcs(transport, setup.can)?.let { dtc = it }
                    dtcAt = now + DTC_PERIOD_MS
                }
                // timestampMs = giờ đọc xong lượt → Dart biết dữ liệu cũ bao lâu.
                latest = TelemetrySnapshot(speed, rpm, fuel, coolant, dtc, System.currentTimeMillis())
            }
        } catch (e: IOException) {
            Log.w(TAG, "Dừng đọc OBD: ${e.message}")
        }
    }

    /** null = hết giờ (giữ số cũ). */
    private suspend fun query(cmd: String): String? =
        try {
            transport.send(cmd)
        } catch (e: ObdTimeoutException) {
            null
        }

    private fun handleLost() {
        if (closedByUser || !isConnected) return
        isConnected = false
        pollJob?.cancel()
        pollJob = null
        onConnectionChanged?.invoke(false, "lost")
        reconnectJob = scope.launch {
            var wait = 1_000L
            while (!closedByUser) {
                delay(wait)
                try {
                    open()
                    onConnectionChanged?.invoke(true, "reconnected")
                    return@launch
                } catch (e: FlutterError) {
                    Log.i(TAG, "Nối lại thất bại: ${e.code}")
                } catch (e: IOException) {
                    Log.i(TAG, "Nối lại thất bại: ${e.message}")
                }
                wait = (wait * 2).coerceAtMost(MAX_BACKOFF_MS)
            }
        }
    }

    private fun safeName(): String? =
        try {
            device.name
        } catch (e: SecurityException) {
            null
        }

    private companion object {
        const val TAG = "VehicleLink"
        const val UNKNOWN = "–"
        const val DEFAULT_TANK_L = 45.0
        const val SLOW_PERIOD_MS = 5_000L
        const val DTC_PERIOD_MS = 30_000L
        const val MAX_BACKOFF_MS = 30_000L
    }
}
