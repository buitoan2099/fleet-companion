import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/features/trip/shared/interrupt_reason_text.dart';
import 'package:fleet_companion/features/trip/shared/interrupted_trip_buttons.dart';
import 'package:fleet_companion/features/trip/shared/trip_stats_row.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tấm cố định đáy màn đang ghi: 3 chỉ số + "Báo sự cố" · "Kết thúc";
/// gián đoạn → "Kết thúc" / "Ghi tiếp".
class TripSheet extends StatelessWidget {
  const TripSheet({
    required this.onEnd,
    required this.onReport,
    this.side = false,
    super.key,
  });

  /// Cột bên phải (điện thoại nằm ngang): kẻ trái thay bo trên, không tay kéo,
  /// cuộn được khi màn thấp.
  final bool side;

  final VoidCallback onEnd;

  /// Mở màn Ghi nhận sự cố (gắn chuyến + vị trí hiện tại); chuyến vẫn tiếp tục ghi.
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (!side)
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          BlocSelector<TripCubit, TripScreenState, TripInterrupted?>(
            selector: (s) => s.status is TripInterrupted
                ? s.status! as TripInterrupted
                : null,
            builder: (context, interrupted) => interrupted == null
                ? const SizedBox.shrink()
                : Text(
                    interruptReasonText(lang, interrupted.reason),
                    style: text.bodyMedium?.copyWith(color: colors.error),
                  ),
          ),
          const TripStatsRow(),
          BlocSelector<TripCubit, TripScreenState, bool>(
            selector: (s) => s.status is TripInterrupted,
            builder: (context, interrupted) => interrupted
                ? const InterruptedTripButtons()
                : Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: onReport,
                          icon: AppIcon(
                            AppIcons.camera,
                            size: 20,
                            color: colors.text,
                          ),
                          label: Text(
                            lang.incidentReport,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.error,
                            foregroundColor: colors.onPrimary,
                          ),
                          onPressed: onEnd,
                          icon: AppIcon(
                            AppIcons.stop,
                            size: 20,
                            color: colors.onPrimary,
                          ),
                          label: Text(
                            lang.tripEndShort,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: side
            ? Border(left: BorderSide(color: colors.outline))
            : Border(top: BorderSide(color: colors.outline)),
        borderRadius: side
            ? null
            : const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      child: SafeArea(
        top: side,
        left: !side,
        minimum: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: side
            ? Center(child: SingleChildScrollView(child: content))
            : content,
      ),
    );
  }
}
