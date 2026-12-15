//
// Created by Văn Toàn on 2/12/26.
//

import Foundation

protocol VehicleSource: AnyObject {
    var isConnected: Bool {get}
    var info: VehicleInfo {get}
    /// Nguồn tự đổi trạng thái sau khi đã kết nối (BLE rớt → "lost", tự nối lại →
    /// "reconnected"). Gọi trên main. Plugin gán trước `connect`, gỡ trước `disconnect`.
    var onConnectionChanged: ((Bool, String?) -> Void)? {get set}
    /// async throws: kết nối BLE nhiều bước, mỗi lớp có lỗi riêng (PigeonError).
    @MainActor func connect(scenario: DrivingScenario) async throws
    func disconnect()
    /// Bản mới nhất, không I/O – gọi mỗi tick của TelemetryStreamHandler.
    func snapshot()->TelemetrySnapshot
}
