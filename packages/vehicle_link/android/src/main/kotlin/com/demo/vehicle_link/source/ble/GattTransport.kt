package com.demo.vehicle_link.source.ble

import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothGattService
import android.bluetooth.BluetoothProfile
import android.bluetooth.BluetoothStatusCodes
import android.content.Context
import android.os.Build
import com.demo.vehicle_link.ErrorCode
import com.demo.vehicle_link.FlutterError
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.io.IOException

/**
 * ELM327 qua BLE là một **cổng nối tiếp giả**: ghi chuỗi lệnh vào đặc tính ghi, trả lời về
 * từng mẩu (≤ MTU − 3 byte, mặc định 20) qua notify, hết trả lời khi gặp dấu nhắc '>'.
 *
 * Hai lớp tuần tự hoá:
 * - [commandLock]: một **lệnh ELM327** một lúc – ghi lệnh mới khi chưa có '>' thì ELM trả
 *   `STOPPED` và huỷ lệnh đang chạy.
 * - [gattLock]: một **thao tác GATT** một lúc – Android chỉ cho một thao tác đang chờ
 *   callback; gọi thêm thì hàm trả `false`, thao tác mất không báo lỗi.
 *
 * Callback GATT chạy trên Binder thread → chỉ `complete` deferred / ghi [buffer] trong
 * `synchronized`, không đụng state khác.
 */
@SuppressLint("MissingPermission") // plugin kiểm BLUETOOTH_CONNECT trước khi tạo transport
class GattTransport(private val context: Context) : ObdTransport {

    private var gatt: BluetoothGatt? = null
    private var tx: BluetoothGattCharacteristic? = null
    private var rx: BluetoothGattCharacteristic? = null

    private val commandLock = Mutex()
    private val gattLock = Mutex()

    private val buffer = StringBuilder()
    @Volatile private var pending: CompletableDeferred<String>? = null
    @Volatile private var gattOp: CompletableDeferred<Int>? = null
    @Volatile private var connecting: CompletableDeferred<Unit>? = null

    /** Đã mở xong (qua lớp 2). Mất kết nối sau thời điểm này mới gọi [onLost]. */
    @Volatile private var opened = false
    @Volatile private var closed = false

    /** Mất kết nối không do [close] (Binder thread). Phần 7: BleSource xử lý. */
    var onLost: (() -> Unit)? = null

    private val callback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(g: BluetoothGatt, status: Int, newState: Int) {
            if (newState == BluetoothProfile.STATE_CONNECTED && status == BluetoothGatt.GATT_SUCCESS) {
                connecting?.complete(Unit)
                return
            }
            if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                val lost = IOException("Mất kết nối GATT (status $status)")
                connecting?.completeExceptionally(lost)
                failPending(lost)
                val wasOpen = opened
                opened = false
                if (wasOpen && !closed) onLost?.invoke()
            }
        }

        override fun onServicesDiscovered(g: BluetoothGatt, status: Int) {
            gattOp?.complete(status)
        }

        override fun onMtuChanged(g: BluetoothGatt, mtu: Int, status: Int) {
            gattOp?.complete(status)
        }

        override fun onDescriptorWrite(g: BluetoothGatt, d: BluetoothGattDescriptor, status: Int) {
            gattOp?.complete(status)
        }

        override fun onCharacteristicWrite(g: BluetoothGatt, c: BluetoothGattCharacteristic, status: Int) {
            gattOp?.complete(status)
        }

        // API 33+: giá trị truyền thẳng (bản cũ đọc c.value có thể bị ghi đè bởi gói sau).
        override fun onCharacteristicChanged(g: BluetoothGatt, c: BluetoothGattCharacteristic, value: ByteArray) {
            onNotify(value)
        }

        @Deprecated("API < 33")
        @Suppress("DEPRECATION")
        override fun onCharacteristicChanged(g: BluetoothGatt, c: BluetoothGattCharacteristic) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) onNotify(c.value ?: return)
        }
    }

    /**
     * Kết nối → tìm service → chọn cặp ghi + notify (lớp 2) → bật notify.
     * Lỗi: [ErrorCode.CONNECT_FAILED] (không nối được / hết [CONNECT_TIMEOUT_MS]),
     * [ErrorCode.DEVICE_INCOMPATIBLE] (không có cặp đặc tính dùng được).
     */
    suspend fun open(device: BluetoothDevice) {
        closed = false
        val connected = CompletableDeferred<Unit>().also { connecting = it }
        // connectGatt từ main: một số máy (Samsung cũ) lỗi khi gọi từ thread nền.
        val g = withContext(Dispatchers.Main) {
            device.connectGatt(context, false, callback, BluetoothDevice.TRANSPORT_LE)
        } ?: throw FlutterError(ErrorCode.CONNECT_FAILED, "connectGatt trả null", null)
        gatt = g

        val ok = try {
            withTimeoutOrNull(CONNECT_TIMEOUT_MS) { connected.await() } != null
        } catch (e: IOException) {
            false
        } finally {
            connecting = null
        }
        if (!ok) {
            close()
            throw FlutterError(ErrorCode.CONNECT_FAILED, "Không kết nối được thiết bị", device.address)
        }

        try {
            // MTU lớn hơn → trả lời dài (VIN, DTC) về ít mẩu hơn. Thất bại không sao.
            runCatchingIo { gattOp("requestMtu") { g.requestMtu(MTU) } }
            val status = gattOp("discoverServices") { g.discoverServices() }
            if (status != BluetoothGatt.GATT_SUCCESS) throw IOException("discoverServices status $status")
        } catch (e: IOException) {
            close()
            throw FlutterError(ErrorCode.CONNECT_FAILED, e.message, device.address)
        }

        val pair = pick(g.services.orEmpty())
        if (pair == null) {
            close()
            throw FlutterError(ErrorCode.DEVICE_INCOMPATIBLE, "Thiết bị không phải bộ đọc OBD", "Không có cặp đặc tính ghi + notify")
        }
        tx = pair.first
        rx = pair.second
        try {
            enableNotify(g, pair.second)
        } catch (e: IOException) {
            close()
            throw FlutterError(ErrorCode.DEVICE_INCOMPATIBLE, "Không bật được notify", e.message)
        }
        opened = true
    }

    override suspend fun send(cmd: String, timeoutMs: Long): String = commandLock.withLock {
        val g = gatt
        val ch = tx
        if (!opened || g == null || ch == null) throw IOException("Chưa kết nối")
        val reply = CompletableDeferred<String>()
        synchronized(buffer) {
            buffer.clear()
            pending = reply
        }
        write(g, ch, "$cmd\r".toByteArray(Charsets.US_ASCII))
        val text = withTimeoutOrNull(timeoutMs) { reply.await() }
        if (text == null) {
            synchronized(buffer) { if (pending === reply) pending = null }
            throw ObdTimeoutException(cmd)
        }
        text
    }

    /** Ngắt hẳn. Luôn `close()` (không chỉ `disconnect()`): không đóng thì sau ~7 lần
     *  Android hết slot GATT → lỗi 133 khi kết nối. */
    fun close() {
        closed = true
        opened = false
        failPending(IOException("Đã đóng kết nối"))
        gatt?.let {
            it.disconnect()
            it.close()
        }
        gatt = null
        tx = null
        rx = null
    }

    // ---------- nội bộ ----------

    private fun onNotify(bytes: ByteArray) {
        synchronized(buffer) {
            buffer.append(String(bytes, Charsets.US_ASCII))
            val i = buffer.indexOf(">")
            if (i < 0) return
            val text = buffer.substring(0, i).replace('\r', '\n').trim()
            buffer.clear()
            pending?.complete(text)
            pending = null
        }
    }

    private fun failPending(e: IOException) {
        synchronized(buffer) {
            pending?.completeExceptionally(e)
            pending = null
        }
        gattOp?.completeExceptionally(e)
    }

    /**
     * Chạy một thao tác GATT và chờ callback của nó; trả status.
     * [start] trả `false` = hệ thống không nhận thao tác (đang có thao tác khác / mất kết nối).
     */
    private suspend fun gattOp(name: String, start: () -> Boolean): Int = gattLock.withLock {
        val done = CompletableDeferred<Int>().also { gattOp = it }
        try {
            if (!start()) throw IOException("$name: hệ thống từ chối thao tác")
            withTimeoutOrNull(GATT_OP_TIMEOUT_MS) { done.await() }
                ?: throw IOException("$name: hết thời gian chờ callback")
        } finally {
            gattOp = null
        }
    }

    @Suppress("DEPRECATION")
    private suspend fun write(g: BluetoothGatt, ch: BluetoothGattCharacteristic, bytes: ByteArray) {
        // Có WRITE (có xác nhận) thì dùng – chậm hơn chút nhưng không mất gói.
        val type = if (ch.properties and BluetoothGattCharacteristic.PROPERTY_WRITE != 0) {
            BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT
        } else {
            BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
        }
        val status = gattOp("write") {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                g.writeCharacteristic(ch, bytes, type) == BluetoothStatusCodes.SUCCESS
            } else {
                ch.writeType = type
                ch.value = bytes
                g.writeCharacteristic(ch)
            }
        }
        if (status != BluetoothGatt.GATT_SUCCESS) throw IOException("Ghi lệnh thất bại (status $status)")
    }

    /** `setCharacteristicNotification` chỉ bật ở phía máy; phải ghi CCCD 0x2902 thì thiết bị
     *  mới gửi. */
    @Suppress("DEPRECATION")
    private suspend fun enableNotify(g: BluetoothGatt, ch: BluetoothGattCharacteristic) {
        if (!g.setCharacteristicNotification(ch, true)) throw IOException("setCharacteristicNotification thất bại")
        val cccd = ch.getDescriptor(ObdUuids.cccd) ?: return // vài clone không có CCCD mà vẫn notify
        val value = if (ch.properties and BluetoothGattCharacteristic.PROPERTY_NOTIFY != 0) {
            BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
        } else {
            BluetoothGattDescriptor.ENABLE_INDICATION_VALUE
        }
        val status = gattOp("writeDescriptor") {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                g.writeDescriptor(cccd, value) == BluetoothStatusCodes.SUCCESS
            } else {
                cccd.value = value
                g.writeDescriptor(cccd)
            }
        }
        if (status != BluetoothGatt.GATT_SUCCESS) throw IOException("Ghi CCCD thất bại (status $status)")
    }

    private suspend fun runCatchingIo(block: suspend () -> Unit) {
        try {
            block()
        } catch (e: IOException) {
            // bỏ qua: thao tác không bắt buộc
        }
    }

    companion object {
        const val CONNECT_TIMEOUT_MS = 10_000L
        private const val GATT_OP_TIMEOUT_MS = 5_000L
        private const val MTU = 185

        /**
         * Chọn đặc tính ghi + notify: theo bảng UUID đã biết trước; không có thì service
         * không chuẩn đầu tiên có cả hai. null = lớp 2 thất bại.
         */
        internal fun pick(services: List<BluetoothGattService>): Pair<BluetoothGattCharacteristic, BluetoothGattCharacteristic>? {
            for (k in ObdUuids.known) {
                val s = services.firstOrNull { it.uuid == k.service } ?: continue
                val w = s.getCharacteristic(k.write)
                val n = s.getCharacteristic(k.notify)
                if (w != null && n != null && canWrite(w) && canNotify(n)) return w to n
            }
            for (s in services) {
                if (s.uuid in ObdUuids.standardServices) continue
                val w = s.characteristics.firstOrNull(::canWrite) ?: continue
                val n = s.characteristics.firstOrNull(::canNotify) ?: continue
                return w to n
            }
            return null
        }

        private fun canWrite(c: BluetoothGattCharacteristic) =
            c.properties and (BluetoothGattCharacteristic.PROPERTY_WRITE or
                BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE) != 0

        private fun canNotify(c: BluetoothGattCharacteristic) =
            c.properties and (BluetoothGattCharacteristic.PROPERTY_NOTIFY or
                BluetoothGattCharacteristic.PROPERTY_INDICATE) != 0
    }
}
