/// API công khai của module `vehicle` – nơi khác (features, module khác)
/// **chỉ** import file này. `data/` là nội bộ, chỉ `app/di` được dùng.
library;

export 'package:fleet_companion/modules/vehicle/domain/entities/ble_device.dart';
export 'package:fleet_companion/modules/vehicle/domain/entities/telemetry.dart';
export 'package:fleet_companion/modules/vehicle/domain/entities/vehicle_connection.dart';
export 'package:fleet_companion/modules/vehicle/domain/entities/vehicle_enums.dart';
export 'package:fleet_companion/modules/vehicle/domain/entities/vehicle_info.dart';
export 'package:fleet_companion/modules/vehicle/domain/repositories/vehicle_repository.dart';
