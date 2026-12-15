package com.demo.vehicle_link

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import android.util.Log
import androidx.core.app.ActivityCompat
import com.demo.vehicle_link.source.SimulatorSource
import com.demo.vehicle_link.source.TelemetryStreamHandler
import com.demo.vehicle_link.source.VehicleSource
import android.bluetooth.BluetoothAdapter
import com.demo.vehicle_link.source.ble.BleDevicesStreamHandler
import com.demo.vehicle_link.source.ble.BleSource
import com.demo.vehicle_link.source.ble.GattTransport
import com.demo.vehicle_link.source.ble.BleScanner
import com.demo.vehicle_link.source.ble.BluetoothPermissions
import com.demo.vehicle_link.trip.LocationPermissions
import com.demo.vehicle_link.trip.NotificationPermissions
import com.demo.vehicle_link.trip.TrackPointStreamHandler
import com.demo.vehicle_link.trip.TripOpenIntent
import com.demo.vehicle_link.trip.TripRecorder
import com.demo.vehicle_link.trip.TripRecordingService
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import kotlinx.coroutines.CancellableContinuation
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancelChildren
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlin.coroutines.cancellation.CancellationException
import kotlin.time.Duration.Companion.milliseconds

/** VehicleLinkPlugin */
class VehicleLinkPlugin :
    FlutterPlugin,
    ActivityAware,
    PluginRegistry.RequestPermissionsResultListener,
    PluginRegistry.NewIntentListener,
    TripRecorder.Listener,
    VehicleLinkHostApi {

    private lateinit var context: Context
    private var activity: ActivityPluginBinding? = null
    private var pendingPermission: CancellableContinuation<LocationPermissionStatus>? = null
    private var pendingNotification: CancellableContinuation<NotificationAccess>? = null
    private var pendingBluetooth: CancellableContinuation<Boolean>? = null

    /** Người dùng vừa bấm thông báo chuyến đi; Dart đọc một lần qua [consumeOpenTripRequest]. */
    private var openTripRequested = false
    private val trackPointHandler = TrackPointStreamHandler()
    private var trackPointChannel: StreamTrackPointsEventChannel? = null

    private var source: VehicleSource? = null
    private var flutterApi: VehicleLinkFlutterApi? = null

    /** Scope chạy trên main thread, sống cùng plugin; huỷ khi engine tháo plugin. */
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    private val telemetryHandler = TelemetryStreamHandler(scope, { source })
    private var telemetryChannel: StreamTelemetryEventChannel? = null

    private val bleDevicesHandler = BleDevicesStreamHandler()
    private var bleDevicesChannel: StreamBleDevicesEventChannel? = null
    private val bleScanner = BleScanner(scope) { bleDevicesHandler.send(it) }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        VehicleLinkHostApi.setUp(binding.binaryMessenger, this)
        flutterApi = VehicleLinkFlutterApi(binding.binaryMessenger)
        telemetryChannel = StreamTelemetryStreamHandler.register(binding.binaryMessenger,telemetryHandler)
        context = binding.applicationContext
        trackPointChannel = StreamTrackPointsStreamHandler.register(binding.binaryMessenger, trackPointHandler)
        bleDevicesChannel = StreamBleDevicesStreamHandler.register(binding.binaryMessenger, bleDevicesHandler)
        TripRecorder.addListener(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        VehicleLinkHostApi.setUp(binding.binaryMessenger, null)
        telemetryChannel?.setStreamHandler(null)
        telemetryChannel = null
        telemetryHandler.stop()
        // KHÔNG dừng chuyến: service ghi độc lập với engine.
        TripRecorder.removeListener(this)
        trackPointChannel?.setStreamHandler(null)
        trackPointChannel = null
        bleScanner.stop()
        bleDevicesChannel?.setStreamHandler(null)
        bleDevicesChannel = null
        scope.coroutineContext.cancelChildren()
        releaseSource()
        flutterApi = null
    }

    // ---------- VehicleLinkHostApi ----------
    override suspend fun connect(
        source: SourceType,
        scenario: DrivingScenario,
        deviceId: String?,
    ) {
        telemetryHandler.stop()
        releaseSource()
        val s: VehicleSource = when (source) {
            SourceType.SIMULATOR -> {
                delay(600.milliseconds)
                SimulatorSource()
            }
            SourceType.BLE -> createBleSource(deviceId)
        }
        // Nguồn tự đổi trạng thái sau khi đã nối (BLE rớt / tự nối lại).
        s.onConnectionChanged = { connected, reason ->
            notifyConnection(connected, reason)
            if (connected) telemetryHandler.start() // vòng đẩy đã tự dừng khi mất kết nối
        }
        s.connect(scenario) // lỗi từng lớp ném FlutterError riêng
        this.source = s
        notifyConnection(true, null)
        telemetryHandler.start()
    }

    /** Kiểm quyền / Bluetooth / id rồi tạo nguồn – chưa kết nối. */
    private fun createBleSource(deviceId: String?): BleSource {
        val adapter = BluetoothPermissions.adapter(context)
            ?: throw FlutterError(ErrorCode.NOT_SUPPORTED, "Máy không có Bluetooth", null)
        if (!BluetoothPermissions.granted(context)) {
            throw FlutterError(ErrorCode.PERMISSION_DENIED, "bluetooth", null)
        }
        if (!adapter.isEnabled) throw FlutterError(ErrorCode.BLUETOOTH_OFF, "Bluetooth đang tắt", null)
        if (deviceId == null || !BluetoothAdapter.checkBluetoothAddress(deviceId)) {
            throw FlutterError(ErrorCode.CONNECT_FAILED, "deviceId không hợp lệ", deviceId)
        }
        bleScanner.stop() // đang quét làm kết nối chậm / lỗi 133 trên nhiều máy
        return BleSource(adapter.getRemoteDevice(deviceId), GattTransport(context), scope)
    }

    /** Gỡ callback trước khi ngắt: nguồn cũ không được báo trạng thái nữa. */
    private fun releaseSource() {
        source?.onConnectionChanged = null
        source?.disconnect()
        source = null
    }

    override fun disconnect() {
        telemetryHandler.stop()
        releaseSource()
        notifyConnection(false, "user")
    }

    override fun isConnected(): Boolean {
        return source?.isConnected == true
    }

    override suspend fun getVehicleInfo(): VehicleInfo {
        return requireSource().info
    }
    override suspend fun readTelemetry(): TelemetrySnapshot {
        return  requireSource().snapshot()
    }

    override fun setTelemetryPeriod(periodMs: Long) {
        telemetryHandler.setPeriod(periodMs)
    }

    // ---------- Quyền vị trí ----------

    override fun checkLocationPermission(): LocationPermissionStatus =
        LocationPermissions.status(context)

    override suspend fun requestLocationPermission(background: Boolean): LocationPermissionStatus {
        val binding = activity ?: throw FlutterError(ErrorCode.NO_ACTIVITY, "Không có Activity để xin quyền", null)
        if (pendingPermission != null) {
            throw FlutterError(ErrorCode.REQUEST_IN_PROGRESS, "Đang chờ kết quả xin quyền", null)
        }
        val permissions = LocationPermissions.permissionsFor(context, background)
            ?: return LocationPermissions.status(context)
        return suspendCancellableCoroutine { cont ->
            pendingPermission = cont
            cont.invokeOnCancellation { pendingPermission = null }
            ActivityCompat.requestPermissions(binding.activity, permissions, LocationPermissions.REQUEST_CODE)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean = when (requestCode) {
        LocationPermissions.REQUEST_CODE -> {
            finishPermissionRequest()
            true
        }
        NotificationPermissions.REQUEST_CODE -> {
            finishNotificationRequest()
            true
        }
        BluetoothPermissions.REQUEST_CODE -> {
            finishBluetoothRequest()
            true
        }
        else -> false
    }

    private fun finishPermissionRequest() {
        val cont = pendingPermission ?: return
        pendingPermission = null
        if (cont.isActive) cont.resume(LocationPermissions.afterRequest(context, activity?.activity))
    }

    // ---------- Quyền thông báo ----------

    override suspend fun checkNotificationPermission(): NotificationAccess =
        NotificationPermissions.status(context)

    override suspend fun requestNotificationPermission(): NotificationAccess {
        val permissions = NotificationPermissions.permissionsToRequest(context)
            ?: return NotificationPermissions.status(context)
        val binding = activity ?: throw FlutterError(ErrorCode.NO_ACTIVITY, "Không có Activity để xin quyền", null)
        if (pendingNotification != null) {
            throw FlutterError(ErrorCode.REQUEST_IN_PROGRESS, "Đang chờ kết quả xin quyền", null)
        }
        // Đã bị chặn: hệ thống trả kết quả ngay, không hiện hộp thoại → gọi lại vô hại.
        return suspendCancellableCoroutine { cont ->
            pendingNotification = cont
            cont.invokeOnCancellation { pendingNotification = null }
            ActivityCompat.requestPermissions(binding.activity, permissions, NotificationPermissions.REQUEST_CODE)
        }
    }

    private fun finishNotificationRequest() {
        val cont = pendingNotification ?: return
        pendingNotification = null
        if (cont.isActive) cont.resume(NotificationPermissions.afterRequest(context, activity?.activity))
    }

    // ---------- Bluetooth ----------

    override suspend fun bluetoothState(): BluetoothState = BluetoothPermissions.state(context)

    override suspend fun requestBluetoothPermission(): Boolean {
        if (BluetoothPermissions.granted(context)) return true
        val binding = activity ?: throw FlutterError(ErrorCode.NO_ACTIVITY, "Không có Activity để xin quyền", null)
        if (pendingBluetooth != null) {
            throw FlutterError(ErrorCode.REQUEST_IN_PROGRESS, "Đang chờ kết quả xin quyền", null)
        }
        return suspendCancellableCoroutine { cont ->
            pendingBluetooth = cont
            cont.invokeOnCancellation { pendingBluetooth = null }
            ActivityCompat.requestPermissions(binding.activity, BluetoothPermissions.required(), BluetoothPermissions.REQUEST_CODE)
        }
    }

    private fun finishBluetoothRequest() {
        val cont = pendingBluetooth ?: return
        pendingBluetooth = null
        if (cont.isActive) cont.resume(BluetoothPermissions.granted(context))
    }

    override suspend fun startBleScan(timeoutMs: Long) {
        val adapter = BluetoothPermissions.adapter(context)
            ?: throw FlutterError(ErrorCode.NOT_SUPPORTED, "Máy không có Bluetooth", null)
        if (!BluetoothPermissions.granted(context)) {
            throw FlutterError(ErrorCode.PERMISSION_DENIED, "bluetooth", null)
        }
        if (!adapter.isEnabled) throw FlutterError(ErrorCode.BLUETOOTH_OFF, "Bluetooth đang tắt", null)
        bleScanner.start(adapter, timeoutMs)
    }

    override fun stopBleScan() = bleScanner.stop()

    override fun openAppSettings() {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", context.packageName, null))
        val act = activity?.activity
        if (act != null) act.startActivity(intent)
        else context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    // ---------- Chuyến đi ----------

    override suspend fun startTrip(config: TripConfig): String {
        if (TripRecorder.current(context)?.state == TripState.RECORDING) {
            throw FlutterError(ErrorCode.TRIP_ACTIVE, "Đang có chuyến đang ghi", null)
        }
        requireCanRecord()
        val id = TripRecorder.begin(context, config)
        try {
            TripRecordingService.start(context)
        } catch (e: IllegalStateException) {
            // Android 12+: ForegroundServiceStartNotAllowedException khi app không hiển thị.
            TripRecorder.end(context)
            throw FlutterError(ErrorCode.START_FAILED, e.message, null)
        }
        TripRecorder.notifyStatus(context)
        return id
    }

    override suspend fun resumeTrip(config: TripConfig) {
        // current() cũng đánh dấu "killed" / "permission" nếu process đã chết.
        val status = TripRecorder.current(context)
            ?: throw FlutterError(ErrorCode.NO_TRIP, "Không có chuyến để ghi tiếp", null)
        if (status.state == TripState.RECORDING) {
            throw FlutterError(ErrorCode.TRIP_ACTIVE, "Chuyến đang được ghi", null)
        }
        requireCanRecord()
        val previousReason = TripRecorder.reopen(context, config)
            ?: throw FlutterError(ErrorCode.NO_TRIP, "Không có chuyến để ghi tiếp", null)
        try {
            TripRecordingService.start(context)
        } catch (e: IllegalStateException) {
            // Android 12+: không được khởi động FGS khi app không hiển thị → về lại gián đoạn.
            TripRecorder.markInterrupted(context, previousReason, showNotification = false)
            throw FlutterError(ErrorCode.START_FAILED, e.message, null)
        }
        TripRecorder.notifyStatus(context)
    }

    /** Đủ quyền vị trí (ít nhất khi dùng app) + GPS bật – điều kiện bắt đầu / ghi tiếp. */
    private fun requireCanRecord() {
        val p = LocationPermissions.status(context)
        if (p.access == LocationAccess.DENIED || p.access == LocationAccess.DENIED_FOREVER) {
            throw FlutterError(ErrorCode.PERMISSION_DENIED, "Chưa có quyền vị trí", null)
        }
        if (!p.serviceEnable) throw FlutterError(ErrorCode.GPS_OFF, "Dịch vụ vị trí đang tắt", null)
    }

    override suspend fun stopTrip() {
        TripRecordingService.stop(context)
        TripRecorder.end(context) // cả khi chuyến đang interrupted (không có service)
    }

    override fun currentTrip(): TripStatus? = TripRecorder.current(context)

    override fun consumeOpenTripRequest(): Boolean {
        val requested = openTripRequested
        openTripRequested = false
        return requested
    }

    // App đang chạy: Activity singleTop nhận intent mới trước onResume → Dart
    // thấy app "resumed" thì cờ đã bật.
    override fun onNewIntent(intent: Intent): Boolean {
        if (!TripOpenIntent.isOpenTrip(intent)) return false
        openTripRequested = true
        return true
    }

    override suspend fun readTrackPoints(tripId: String, afterSeq: Long, limit: Long): List<TrackPoint> =
        // Chạy trên thread ghi: không tranh journal với TripRecorder.record, không chặn main.
        onTripIo { TripRecorder.readAfter(context, tripId, afterSeq, limit.toInt()) }

    override suspend fun listTripJournals(): List<String> = onTripIo { TripRecorder.listJournals(context) }

    override suspend fun deleteTripJournal(tripId: String) {
        val deleted = onTripIo { TripRecorder.deleteJournal(context, tripId) }
        if (!deleted) throw FlutterError(ErrorCode.TRIP_ACTIVE, "Chuyến chưa kết thúc, không xoá journal", null)
    }

    /** Chạy [block] trên ioThread của TripRecorder, trả kết quả về coroutine. */
    private suspend fun <T> onTripIo(block: () -> T): T =
        suspendCancellableCoroutine { cont ->
            TripRecorder.ioHandler.post {
                try {
                    cont.resume(block())
                } catch (e: Exception) {
                    cont.resumeWithException(e)
                }
            }
        }

    // ---------- TripRecorder.Listener (main thread) ----------

    override fun onPoint(point: TrackPoint) = trackPointHandler.send(point)

    override fun onStatusChanged(status: TripStatus?) {
        scope.launch {
            try {
                flutterApi?.onTripStatusChanged(status)
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                Log.w("VehicleLink", "Gửi trạng thái chuyến thất bại", e)
            }
        }
    }

    // ---------- ActivityAware ----------

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        attach(binding)
        // App đã chết, mở lại từ thông báo: intent nằm sẵn trên Activity mới.
        if (TripOpenIntent.isOpenTrip(binding.activity.intent)) openTripRequested = true
    }

    private fun attach(binding: ActivityPluginBinding) {
        activity = binding
        binding.addRequestPermissionsResultListener(this)
        binding.addOnNewIntentListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    // Xoay màn: Activity mới giữ intent cũ → không đọc lại (tránh mở màn lần nữa).
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        attach(binding)

    override fun onDetachedFromActivity() {
        activity?.removeRequestPermissionsResultListener(this)
        activity?.removeOnNewIntentListener(this)
        activity = null
        finishPermissionRequest() // không để Dart chờ mãi
        finishNotificationRequest()
        finishBluetoothRequest()
    }

    private fun requireSource(): VehicleSource {
        val s = source
        if (s == null || !s.isConnected) {
            throw FlutterError(ErrorCode.NOT_CONNECTED, "Chưa kết nối xe", null)
        }
        return s
    }

    private fun notifyConnection(connected: Boolean, reason: String?) {
        scope.launch {
            try {
                flutterApi?.onConnectionChanged(connected, reason)
            } catch (e: CancellationException) {
                throw e                       // bị huỷ (engine tháo plugin) không phải lỗi → ném lại
            } catch (e: Exception) {
                Log.w("VehicleLink", "Gửi trạng thái kết nối thất bại", e)
            }
        }
    }
}
