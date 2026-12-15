package com.demo.vehicle_link.source.ble

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat
import com.demo.vehicle_link.BluetoothState

object BluetoothPermissions {
    const val REQUEST_CODE = 4203

    /**
     * Android 12+: SCAN (khai `neverForLocation` → không cần vị trí) + CONNECT.
     * Android ≤ 11: quét BLE cần quyền vị trí (và GPS bật, nếu không quét không ra gì).
     */
    fun required(): Array<String> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            arrayOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

    fun granted(context: Context): Boolean =
        required().all {
            ContextCompat.checkSelfPermission(context, it) == PackageManager.PERMISSION_GRANTED
        }

    /** null = máy không có Bluetooth. */
    fun adapter(context: Context): BluetoothAdapter? =
        context.getSystemService(BluetoothManager::class.java)?.adapter

    /**
     * Thứ tự kiểm giống iOS: không có BLE → chưa cấp quyền → tắt → bật.
     * (iOS chưa cấp quyền thì không đọc được bật / tắt.)
     */
    fun state(context: Context): BluetoothState {
        val adapter = adapter(context)
        val hasLe = context.packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE)
        return when {
            adapter == null || !hasLe -> BluetoothState.UNSUPPORTED
            !granted(context) -> BluetoothState.UNAUTHORIZED
            !adapter.isEnabled -> BluetoothState.OFF
            else -> BluetoothState.ON
        }
    }
}
