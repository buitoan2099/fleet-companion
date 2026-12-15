package com.demo.vehicle_link.source.ble

import java.util.UUID

/** UUID / tên hay gặp của bộ đọc OBD BLE (kiểm lại bằng nRF Connect với thiết bị thật). */
object ObdUuids {
    /** Service + đặc tính ghi lệnh + đặc tính notify trả lời. */
    data class Channel(val service: UUID, val write: UUID, val notify: UUID)

    /** UUID 16 bit → UUID đầy đủ theo base của Bluetooth SIG. */
    fun short(hex: String): UUID = UUID.fromString("0000$hex-0000-1000-8000-00805f9b34fb")

    val known = listOf(
        Channel(short("fff0"), write = short("fff2"), notify = short("fff1")), // Vgate, nhiều clone
        Channel(short("ffe0"), write = short("ffe1"), notify = short("ffe1")), // module HM-10
        Channel(short("18f0"), write = short("2af1"), notify = short("2af0")), // OBDLink CX…
    )

    val services: Set<UUID> = known.map { it.service }.toSet()

    /** Service chuẩn (GAP, GATT, Device Information, Battery) – không phải kênh dữ liệu. */
    val standardServices: Set<UUID> = setOf("1800", "1801", "180a", "180f").map(::short).toSet()

    /** Client Characteristic Configuration – ghi vào đây mới bật được notify. */
    val cccd: UUID = short("2902")

    private val nameHints = listOf("OBD", "ELM", "V-LINK", "VLINK", "ICAR", "VGATE", "VEEPEAK")

    fun nameHint(name: String?): Boolean {
        val upper = name?.uppercase() ?: return false
        return nameHints.any { upper.contains(it) }
    }

    fun isLikelyObd(serviceUuids: Collection<UUID>, name: String?): Boolean =
        serviceUuids.any { it in services } || nameHint(name)
}
