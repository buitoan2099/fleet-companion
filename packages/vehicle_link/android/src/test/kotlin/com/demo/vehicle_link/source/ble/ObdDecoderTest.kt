package com.demo.vehicle_link.source.ble

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ObdDecoderTest {

    @Test
    fun speed_withAndWithoutSpaces() {
        assertEquals(60.0, ObdDecoder.speedKmh("410D3C"))
        assertEquals(60.0, ObdDecoder.speedKmh("41 0D 3C"))
        assertEquals(0.0, ObdDecoder.speedKmh("410D00"))
    }

    @Test
    fun speed_afterSearchingLine() {
        assertEquals(60.0, ObdDecoder.speedKmh("SEARCHING...\n410D3C"))
    }

    @Test
    fun errorRepliesAreNull() {
        for (raw in listOf("NO DATA", "?", "STOPPED", "CAN ERROR", "UNABLE TO CONNECT", "", "410D")) {
            assertNull(ObdDecoder.speedKmh(raw), raw)
        }
    }

    @Test
    fun rpm() {
        assertEquals(1726L, ObdDecoder.rpm("410C1AF8"))
        assertEquals(1726L, ObdDecoder.rpm("41 0C 1A F8"))
        assertNull(ObdDecoder.rpm("410C1A")) // thiếu byte B
    }

    @Test
    fun fuelAndCoolant() {
        assertEquals(128 * 100.0 / 255, ObdDecoder.fuelPercent("412F80"))
        assertEquals(83.0, ObdDecoder.coolantC("41057B"))
        assertEquals(-40.0, ObdDecoder.coolantC("410500"))
    }

    @Test
    fun replyForOtherPidIsIgnored() {
        assertNull(ObdDecoder.speedKmh("410C1AF8"))
    }

    @Test
    fun supportedPids_bitmask() {
        // BE = 1011 1110 → 01, 03, 04, 05, 06, 07; 1F → 0C..10; A8 → 11, 13, 15; 13 → 1C, 1F, 20
        val pids = ObdDecoder.supportedPids("4100BE1FA813")!!
        assertTrue(0x0D in pids)
        assertTrue(0x0C in pids)
        assertTrue(0x05 in pids)
        assertFalse(0x02 in pids)
        assertTrue(0x20 in pids)
    }

    @Test
    fun supportedPids_mergesEcus() {
        val pids = ObdDecoder.supportedPids("SEARCHING...\n4100 80000000\n4100 00080000")!!
        assertEquals(setOf(0x01, 0x0D), pids)
    }

    @Test
    fun supportedPids_errorIsNull() {
        assertNull(ObdDecoder.supportedPids("UNABLE TO CONNECT"))
        assertNull(ObdDecoder.supportedPids("NO DATA"))
    }

    @Test
    fun isCan() {
        assertTrue(ObdDecoder.isCan("A6"))
        assertTrue(ObdDecoder.isCan("6"))
        assertTrue(ObdDecoder.isCan("A9"))
        assertFalse(ObdDecoder.isCan("A3")) // ISO 9141-2
        assertFalse(ObdDecoder.isCan("5"))
    }

    @Test
    fun decodeDtc_letters() {
        assertEquals("P0301", ObdDecoder.decodeDtc("0301"))
        assertEquals("P0171", ObdDecoder.decodeDtc("0171"))
        assertEquals("C0035", ObdDecoder.decodeDtc("4035"))
        assertEquals("B1234", ObdDecoder.decodeDtc("9234"))
        assertEquals("U0100", ObdDecoder.decodeDtc("C100"))
        assertNull(ObdDecoder.decodeDtc("0000"))
    }

    @Test
    fun dtcs_can_skipsCountByte() {
        assertEquals(listOf("P0301", "P0171"), ObdDecoder.dtcs("43020301 0171", can = true))
    }

    @Test
    fun dtcs_nonCan_threePerLinePadded() {
        assertEquals(
            listOf("P0301", "P0171", "P0420"),
            ObdDecoder.dtcs("43 03 01 01 71 00 00\n43 04 20 00 00 00 00", can = false),
        )
    }

    @Test
    fun dtcs_noData_isEmpty_garbage_isNull() {
        assertEquals(emptyList(), ObdDecoder.dtcs("NO DATA", can = true))
        assertEquals(emptyList(), ObdDecoder.dtcs("4300", can = true))
        assertNull(ObdDecoder.dtcs("?", can = true))
    }

    @Test
    fun vin_canMultiFrame() {
        val raw = "014\n0:490201314731\n1:4A433534343452\n2:37323532333637"
        assertEquals("1G1JC5444R7252367", ObdDecoder.vin(raw))
    }

    @Test
    fun vin_nonCanLines() {
        val raw = """
            49 02 01 00 00 00 31
            49 02 02 44 34 47 50
            49 02 03 30 30 52 35
            49 02 04 35 42 31 32
            49 02 05 33 34 35 36
        """.trimIndent()
        assertEquals("1D4GP00R55B123456", ObdDecoder.vin(raw))
    }

    @Test
    fun vin_unsupported() {
        assertNull(ObdDecoder.vin("NO DATA"))
        assertNull(ObdDecoder.vin("490201313233")) // quá ngắn
    }
}
