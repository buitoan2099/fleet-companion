import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/features/trip/shared/elapsed_chip.dart';
import 'package:fleet_companion/features/trip/shared/interrupt_reason_text.dart';
import 'package:fleet_companion/features/trip/shared/interrupted_trip_buttons.dart';
import 'package:fleet_companion/features/trip/shared/trip_stats_row.dart';
import 'package:fleet_companion/features/trip/trip/widgets/driving_scene.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/responsive/window_size.dart';
import 'package:fleet_companion/shared/ui/widgets/app_card.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tab Chuyến đi khi đang có chuyến: cảnh xe chạy + đồng hồ + 3 chỉ số + nút
/// mở màn đang ghi (bản đồ). Gián đoạn → lý do + "Kết thúc" / "Ghi tiếp".
class ActiveTripView extends StatelessWidget {
  const ActiveTripView({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ContentWidth.form),
          child: BlocBuilder<TripCubit, TripScreenState>(
            buildWhen: (prev, next) =>
                prev.status.runtimeType != next.status.runtimeType ||
                prev.points.isEmpty != next.points.isEmpty,
            builder: (context, state) {
              final status = state.status;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [
                  Row(
                    spacing: AppSpacing.sm,
                    children: [
                      Expanded(
                        child: Text(
                          lang.tripActiveTitle,
                          style: text.titleLarge?.copyWith(color: colors.text),
                        ),
                      ),
                      switch (status) {
                        final TripRecording s => ElapsedChip(
                          startedAt: s.elapsedFrom,
                        ),
                        _ => StatusChip(
                          label: lang.tripStatusInterrupted,
                          tone: Tone.error,
                          showDot: true,
                        ),
                      },
                    ],
                  ),
                  AppCard(
                    padding: EdgeInsets.zero,
                    onTap: onOpen,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BlocSelector<
                          TripCubit,
                          TripScreenState,
                          (bool, double?)
                        >(
                          selector: (s) => (
                            s.status is TripRecording,
                            s.metrics.currentSpeedKmh,
                          ),
                          builder: (context, v) =>
                              DrivingScene(moving: v.$1, speedKmh: v.$2),
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            AppSpacing.lg,
                          ),
                          child: TripStatsRow(),
                        ),
                      ],
                    ),
                  ),
                  if (status case final TripInterrupted interrupted) ...[
                    Text(
                      '${interruptReasonText(lang, interrupted.reason)} '
                      '${lang.tripInterruptedChoice}',
                      style: text.bodyMedium?.copyWith(color: colors.error),
                    ),
                    const InterruptedTripButtons(),
                  ] else ...[
                    if (state.points.isEmpty)
                      Center(child: StatusChip(label: lang.tripWaitingGps)),
                    FilledButton.icon(
                      onPressed: onOpen,
                      icon: AppIcon(
                        AppIcons.route,
                        size: 20,
                        color: colors.onPrimary,
                      ),
                      label: Text(lang.tripView),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
