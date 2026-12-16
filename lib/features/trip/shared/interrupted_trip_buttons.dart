import 'dart:async';

import 'package:fleet_companion/features/trip/shared/trip_actions.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:flutter/material.dart';

/// Chuyến gián đoạn: "Kết thúc" (viền error) · "Ghi tiếp" (chính, rộng hơn).
class InterruptedTripButtons extends StatelessWidget {
  const InterruptedTripButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              side: BorderSide(color: colors.error),
            ),
            onPressed: () => unawaited(TripActions.confirmEnd(context)),
            icon: AppIcon(AppIcons.stop, size: 20, color: colors.error),
            label: Text(lang.tripEndShort),
          ),
        ),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => unawaited(TripActions.resume(context)),
            icon: AppIcon(AppIcons.play, size: 20, color: colors.onPrimary),
            label: Text(lang.tripResume),
          ),
        ),
      ],
    );
  }
}
