package com.demo.vehicle_link

/**
 * Mã lỗi gửi về Dart qua `FlutterError(code, …)`.
 *
 * Phải khớp `VehicleLinkErrorCode` (lib/src/vehicle_link_error_code.dart) và
 * `ErrorCode.swift` – `test/error_code_test.dart` kiểm tra. Ý nghĩa từng mã
 * ghi ở bản Dart. Không gõ chuỗi mã trực tiếp trong `FlutterError(…)`.
 */
object ErrorCode {
    const val NOT_CONNECTED = "NOT_CONNECTED"
    const val CONNECT_FAILED = "CONNECT_FAILED"
    const val NOT_SUPPORTED = "NOT_SUPPORTED"
    const val PERMISSION_DENIED = "PERMISSION_DENIED"
    const val GPS_OFF = "GPS_OFF"
    const val TRIP_ACTIVE = "TRIP_ACTIVE"
    const val NO_TRIP = "NO_TRIP"
    const val START_FAILED = "START_FAILED"
    const val NO_ACTIVITY = "NO_ACTIVITY"
    const val REQUEST_IN_PROGRESS = "REQUEST_IN_PROGRESS"
    const val BLUETOOTH_OFF = "BLUETOOTH_OFF"
    const val DEVICE_INCOMPATIBLE = "DEVICE_INCOMPATIBLE"
    const val VEHICLE_NOT_RESPONDING = "VEHICLE_NOT_RESPONDING"
}
