package com.demo.vehicle_link.source

import android.os.SystemClock
import com.demo.vehicle_link.DrivingScenario
import com.demo.vehicle_link.TelemetrySnapshot
import com.demo.vehicle_link.VehicleInfo
import kotlin.math.sin

class SimulatorSource : VehicleSource {
    override var isConnected: Boolean = false
        private set

    override var info: VehicleInfo = VehicleInfo(
        vin = "MHFXW42G8M4000001",
        model = "Toyota Vios",
        plate = "51H-123.45",
        fuelCapacityL = 42.0,
    )

    override var onConnectionChanged: ((Boolean, String?) -> Unit)? = null

    private var scenario = DrivingScenario.CITY
    private var startedAt = 0L;

    override suspend fun connect(scenario: DrivingScenario) {
        this.scenario = scenario
        this.startedAt = SystemClock.elapsedRealtime()
        isConnected = true
    }

    override fun disconnect() {
        isConnected = false
    }

    override fun snapshot(): TelemetrySnapshot {
        val t = (SystemClock.elapsedRealtime() - startedAt) / 1000.0   // giây
        val (base, amplitude) = when (scenario) {
            DrivingScenario.CITY -> 30.0 to 25.0
            DrivingScenario.HIGHWAY -> 95.0 to 12.0
            DrivingScenario.INCIDENT -> 45.0 to 30.0
        }
        val speed = (base + amplitude * sin(t / 6)).coerceAtLeast(0.0)
        val fuelPerSec = if (scenario == DrivingScenario.CITY) 1.0 else 1.0 / 60
        return TelemetrySnapshot(
            speedKmh = speed,
            rpm = (800 + speed * 32).toLong(),
            fuelPercent = (62 - t * fuelPerSec).coerceIn(5.0, 100.0),
            coolantC = (70 + t * 0.5).coerceAtMost(92.0),
            //https://obd-data.com/pids/
            dtcCodes = if (scenario == DrivingScenario.INCIDENT && t > 20) listOf("P0301") else emptyList(),
            timestampMs = System.currentTimeMillis(),
        )
    }
}