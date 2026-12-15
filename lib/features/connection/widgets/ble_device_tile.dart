import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/widgets/list_item_card.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:flutter/material.dart';

/// Một thiết bị BLE trong danh sách quét. Đang chọn → viền primary + dấu ✓.
class BleDeviceTile extends StatelessWidget {
  const BleDeviceTile({
    required this.name,
    required this.selected,
    this.rssi,
    this.obd = false,
    this.onTap,
    super.key,
  });

  /// `null` → "Thiết bị không tên".
  final String? name;

  /// `null`: không thấy trong lần quét này (thiết bị đã dùng nhưng đang ở xa).
  final int? rssi;
  final bool obd;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final rssi = this.rssi;
    return ListItemCard(
      highlighted: selected,
      dimmed: rssi == null && !selected,
      onTap: onTap,
      leading: ToneAvatar(
        icon: obd ? AppIcons.obdDevice : AppIcons.bluetooth,
        tone: obd ? Tone.primary : Tone.neutral,
      ),
      title: name ?? lang.vehicleUnnamedDevice,
      subtitle: rssi == null
          ? lang.vehicleNotInRange
          : lang.vehicleSignal(rssi),
      trailing: selected
          ? AppIcon(AppIcons.check, size: 20, color: context.appColors.primary)
          : null,
    );
  }
}
