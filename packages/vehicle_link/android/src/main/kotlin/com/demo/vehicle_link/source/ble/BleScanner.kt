package com.demo.vehicle_link.source.ble

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.le.BluetoothLeScanner
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.os.SystemClock
import android.util.Log
import com.demo.vehicle_link.BleDevice
import com.demo.vehicle_link.ErrorCode
import com.demo.vehicle_link.FlutterError
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * Quét BLE, gộp theo id, phát **cả danh sách** tối đa 1 lần / giây qua [emit].
 *
 * Quét hết (không `ScanFilter` theo UUID): không chắc UUID của mọi bộ OBD, lọc cứng thì
 * bộ lạ không bao giờ hiện → tự xếp nhóm bằng [BleDevice.likelyObd]. Đổi lại tốn pin hơn
 * → luôn có hạn giờ.
 *
 * Chạy trên main thread: [scope] là Main, `ScanCallback` mặc định cũng về main → [found]
 * không cần khoá.
 */
class BleScanner(
    private val scope: CoroutineScope,
    private val emit: (List<BleDevice>) -> Unit,
) {
    private class Seen(val device: BleDevice, val atMs: Long)

    private val found = LinkedHashMap<String, Seen>()
    private var scanner: BluetoothLeScanner? = null
    private var job: Job? = null

    private val callback = object : ScanCallback() {
        override fun onScanResult(callbackType: Int, result: ScanResult) = add(result)

        override fun onBatchScanResults(results: MutableList<ScanResult>) = results.forEach(::add)

        // 2 = SCAN_FAILED_APPLICATION_REGISTRATION_FAILED: thường do quét quá 5 lần / 30 s.
        override fun onScanFailed(errorCode: Int) {
            Log.w(TAG, "Quét BLE thất bại: $errorCode")
            stop()
        }
    }

    @SuppressLint("MissingPermission") // plugin kiểm quyền trước khi gọi start()
    private fun add(r: ScanResult) {
        val record = r.scanRecord
        // Tên trong gói quảng bá mới nhất; device.name là tên hệ thống cache (cần CONNECT).
        val name = record?.deviceName ?: try {
            r.device.name
        } catch (e: SecurityException) {
            null
        }
        val uuids = record?.serviceUuids.orEmpty().map { it.uuid }
        found[r.device.address] = Seen(
            BleDevice(
                id = r.device.address,
                name = name,
                rssi = r.rssi.toLong(),
                likelyObd = ObdUuids.isLikelyObd(uuids, name),
            ),
            SystemClock.elapsedRealtime(),
        )
    }

    /** Quét lại từ đầu trong [timeoutMs]. Lỗi: [ErrorCode.BLUETOOTH_OFF]. */
    @SuppressLint("MissingPermission")
    fun start(adapter: BluetoothAdapter, timeoutMs: Long) {
        stop()
        found.clear()
        // null khi Bluetooth tắt.
        val s = adapter.bluetoothLeScanner
            ?: throw FlutterError(ErrorCode.BLUETOOTH_OFF, "Bluetooth đang tắt", null)
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
            .build()
        s.startScan(null, settings, callback)
        scanner = s
        emitNow() // xoá danh sách cũ bên Dart ngay
        job = scope.launch {
            val until = SystemClock.elapsedRealtime() + timeoutMs
            while (SystemClock.elapsedRealtime() < until) {
                delay(EMIT_INTERVAL_MS)
                emitNow()
            }
            stop()
        }
    }

    @SuppressLint("MissingPermission")
    fun stop() {
        job?.cancel()
        job = null
        val s = scanner ?: return
        scanner = null
        try {
            s.stopScan(callback)
        } catch (e: IllegalStateException) {
            // Bluetooth vừa tắt: hệ thống đã tự dừng quét.
        }
    }

    private fun emitNow() {
        val now = SystemClock.elapsedRealtime()
        // Lâu không thấy lại → đã đi xa / tắt.
        found.values.removeAll { now - it.atMs > STALE_MS }
        emit(
            found.values
                .map { it.device }
                .sortedWith(compareBy<BleDevice>({ !it.likelyObd }, { -it.rssi })),
        )
    }

    private companion object {
        const val TAG = "VehicleLink"
        const val EMIT_INTERVAL_MS = 1_000L
        const val STALE_MS = 10_000L
    }
}
