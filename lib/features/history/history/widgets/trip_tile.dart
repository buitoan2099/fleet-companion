import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/widgets/list_item_card.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:flutter/material.dart';

/// Một chuyến trong danh sách lịch sử.
class TripTile extends StatelessWidget {
  const TripTile({
    required this.trip,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final TripSummary trip;
  final VoidCallback onTap;

  /// Đang hiện ở pane chi tiết (màn rộng) → viền primary.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final f = AppFormat.of(context);
    final lang = f.lang;
    final interrupted = trip.interruptReason != null;
    return ListItemCard(
      onTap: onTap,
      highlighted: selected,
      leading: interrupted
          ? const ToneAvatar(icon: AppIcons.alertTriangle, tone: Tone.error)
          : const ToneAvatar(icon: AppIcons.route, tone: Tone.primary),
      title: lang.historyTripTitle(f.time(trip.startedAt)),
      subtitle: lang.historyTripSummary(
        f.day(trip.startedAt),
        trip.distanceKm,
        f.duration(trip.duration),
      ),
      trailing: trip.synced
          ? StatusChip(
              label: lang.syncStatusSynced,
              tone: Tone.success,
              icon: AppIcons.check,
              dense: true,
            )
          : StatusChip(
              label: lang.syncStatusPending,
              tone: Tone.warning,
              icon: AppIcons.cloudOff,
              dense: true,
            ),
    );
  }
}
