//
// Created by Văn Toàn on 2/12/26.
//

import Foundation

class SimulatorSource: VehicleSource {
    private(set) var isConnected = false
    var onConnectionChanged: ((Bool, String?) -> Void)?

    let info = VehicleInfo(
        vin: "MHFXW42G8M4000001",
        model: "Toyota Vios",
        plate: "51H-123.45",
        fuelCapacityL: 42.0
    )

    private var _scenario = DrivingScenario.city
    private var _startAt: TimeInterval = 0

    @MainActor func connect(scenario: DrivingScenario) async throws {
        _scenario = scenario
        _startAt = ProcessInfo.processInfo.systemUptime
        isConnected = true
    }

    func disconnect() {
        isConnected = false
    }

    func snapshot() -> TelemetrySnapshot {
        let t = ProcessInfo.processInfo.systemUptime - _startAt  // giây
        let (base, amplitude): (Double, Double)
        switch _scenario {
        case .city:
            (base, amplitude) = (30, 25)
        case .highway:
            (base, amplitude) = (95, 12)
        case .incident:
            (base, amplitude) = (45, 30)
        }
        let speed = max(0, base + amplitude * sin(t / 6))
        let fuelPerSec = (_scenario == .city) ? 1.0 : 1.0 / 60
        return TelemetrySnapshot(
            speedKmh: speed,
            rpm: Int64(800 + speed * 32),
            fuelPercent: min(100, max(5, 62 - t * fuelPerSec)),
            coolantC: min(92, 70 + t * 0.5),
            dtcCodes: (_scenario == .incident && t > 20) ? ["P0301"] : [],
            timestampMs: Int64(Date().timeIntervalSince1970 * 1000)
        )
    }
}
