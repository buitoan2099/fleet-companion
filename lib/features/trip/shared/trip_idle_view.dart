import 'dart:async';

import 'package:fleet_companion/features/trip/shared/trip_actions.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/widgets/empty_state.dart';
import 'package:flutter/material.dart';

/// Chưa có chuyến: lời mời + "Bắt đầu chuyến đi" (tab Chuyến đi, pane phải
/// của Bảng điều khiển trên màn rộng).
class TripIdleView extends StatelessWidget {
  const TripIdleView({this.openRecordingOnStart = true, super.key});

  /// Bắt đầu xong có mở màn đang ghi (toàn màn) không.
  final bool openRecordingOnStart;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    return EmptyState(
      illustration: AppIllustrations.emptyTrips,
      title: lang.tripIdleTitle,
      description: lang.tripIdleHint,
      action: FilledButton.icon(
        onPressed: () => unawaited(
          TripActions.start(context, openRecording: openRecordingOnStart),
        ),
        icon: AppIcon(AppIcons.play, size: 20, color: colors.onPrimary),
        label: Text(lang.startTrip),
      ),
    );
  }
}
