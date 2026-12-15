import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:flutter/material.dart';

/// Chip trạng thái kết nối ở đầu thẻ nguồn (Simulator / Bluetooth).
class ConnectionChip extends StatelessWidget {
  const ConnectionChip({required this.connection, super.key});

  final VehicleConnection connection;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final (label, tone) = switch (connection) {
      VehicleConnecting() => (lang.vehicleConnecting, Tone.primary),
      VehicleConnected(:final source) => (
        lang.vehicleConnectedVia(switch (source) {
          VehicleSourceType.simulator => lang.vehicleSourceSimulator,
          VehicleSourceType.ble => lang.vehicleSourceBluetooth,
        }),
        Tone.success,
      ),
      VehicleDisconnected(failure: _?) => (
        lang.vehicleConnectFailed,
        Tone.error,
      ),
      VehicleDisconnected() => (lang.vehicleReady, Tone.success),
    };
    return StatusChip(label: label, tone: tone, showDot: true);
  }
}
