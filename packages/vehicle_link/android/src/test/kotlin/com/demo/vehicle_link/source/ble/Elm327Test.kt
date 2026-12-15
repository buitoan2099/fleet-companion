package com.demo.vehicle_link.source.ble

import com.demo.vehicle_link.ErrorCode
import com.demo.vehicle_link.FlutterError
import kotlinx.coroutines.runBlocking
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** Transport giả: trả lời theo bảng; lệnh không có trong bảng → hết giờ. */
private class FakeTransport(private val replies: Map<String, String>) : ObdTransport {
    val sent = mutableListOf<String>()

    override suspend fun send(cmd: String, timeoutMs: Long): String {
        sent.add(cmd)
        return replies[cmd] ?: throw ObdTimeoutException(cmd)
    }
}

private val okSetup = mapOf(
    "ATZ" to "ATZ\n\nELM327 v1.5",
    "ATE0" to "ATE0\nOK",
    "ATL0" to "OK",
    "ATS0" to "OK",
    "ATH0" to "OK",
    "ATSP0" to "OK",
    "0100" to "SEARCHING...\n4100BE1FA813",
    "ATDPN" to "A6",
)

class Elm327Test {

    @Test
    fun init_ok_returnsPidsAndProtocol() = runBlocking {
        val t = FakeTransport(okSetup)
        val setup = Elm327.init(t)
        assertTrue(0x0D in setup.pids)
        assertTrue(setup.can)
        assertEquals(listOf("ATZ", "ATE0", "ATL0", "ATS0", "ATH0", "ATSP0", "0100", "ATDPN"), t.sent)
    }

    @Test
    fun init_noAnswerToAtz_isIncompatible() = runBlocking {
        val e = assertFailsWith<FlutterError> { Elm327.init(FakeTransport(emptyMap())) }
        assertEquals(ErrorCode.DEVICE_INCOMPATIBLE, e.code)
    }

    @Test
    fun init_notElm_isIncompatible() = runBlocking {
        val e = assertFailsWith<FlutterError> { Elm327.init(FakeTransport(okSetup + ("ATZ" to "HM-10 OK"))) }
        assertEquals(ErrorCode.DEVICE_INCOMPATIBLE, e.code)
    }

    @Test
    fun init_vehicleSilent_isNotResponding() = runBlocking {
        for (reply in listOf("SEARCHING...\nUNABLE TO CONNECT", "NO DATA")) {
            val e = assertFailsWith<FlutterError> { Elm327.init(FakeTransport(okSetup + ("0100" to reply))) }
            assertEquals(ErrorCode.VEHICLE_NOT_RESPONDING, e.code, reply)
        }
        val e = assertFailsWith<FlutterError> { Elm327.init(FakeTransport(okSetup - "0100")) }
        assertEquals(ErrorCode.VEHICLE_NOT_RESPONDING, e.code)
    }

    @Test
    fun init_noSpeedNorRpm_isNotResponding() = runBlocking {
        // 80000000: chỉ PID 01
        val e = assertFailsWith<FlutterError> { Elm327.init(FakeTransport(okSetup + ("0100" to "410080000000"))) }
        assertEquals(ErrorCode.VEHICLE_NOT_RESPONDING, e.code)
    }

    @Test
    fun init_nonCan() = runBlocking {
        assertFalse(Elm327.init(FakeTransport(okSetup + ("ATDPN" to "A3"))).can)
    }

    @Test
    fun readVin_unsupportedOrTimeout_isNull() = runBlocking {
        assertNull(Elm327.readVin(FakeTransport(mapOf("0902" to "NO DATA"))))
        assertNull(Elm327.readVin(FakeTransport(emptyMap())))
    }

    @Test
    fun readDtcs() = runBlocking {
        assertEquals(listOf("P0301"), Elm327.readDtcs(FakeTransport(mapOf("03" to "4301 0301")), can = true))
        assertNull(Elm327.readDtcs(FakeTransport(emptyMap()), can = true))
    }
}
