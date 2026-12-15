package com.demo.vehicle_link.source.ble

import com.demo.vehicle_link.BleDevice
import com.demo.vehicle_link.PigeonEventSink
import com.demo.vehicle_link.StreamBleDevicesStreamHandler

/** Đẩy danh sách thiết bị quét được lên Dart. Không có người nghe → bỏ (quét lại là có). */
class BleDevicesStreamHandler : StreamBleDevicesStreamHandler() {
    private var sink: PigeonEventSink<List<BleDevice>>? = null

    override fun onListen(p0: Any?, sink: PigeonEventSink<List<BleDevice>>) {
        this.sink = sink
    }

    override fun onCancel(p0: Any?) {
        sink = null
    }

    /** Gọi trên main thread. */
    fun send(devices: List<BleDevice>) {
        sink?.success(devices)
    }
}
