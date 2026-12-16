import 'package:fleet_companion/features/history/history/widgets/week_bar_chart.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:fleet_companion/shared/ui/widgets/app_card.dart';
import 'package:fleet_companion/shared/ui/widgets/inline_stat.dart';
import 'package:fleet_companion/shared/ui/widgets/section_title.dart';
import 'package:flutter/material.dart';

/// Thẻ "Tuần này": biểu đồ km mỗi ngày + tổng quãng đường, số chuyến, thời
/// gian lái của 7 ngày gần nhất.
class WeekCard extends StatelessWidget {
  const WeekCard({required this.week, super.key});

  final WeekStats week;

  @override
  Widget build(BuildContext context) {
    final f = AppFormat.of(context);
    final lang = f.lang;
    final colors = context.appColors;
    final small = context.textTheme.bodySmall?.copyWith(
      color: colors.textMuted,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SectionTitle(lang.historyThisWeek),
              const Spacer(),
              Text(
                '${f.dayMonth(week.firstDay)} – ${f.dayMonth(week.lastDay)}',
                style: small,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(lang.historyDailyDistance, style: small),
          const SizedBox(height: AppSpacing.md),
          WeekBarChart(week: week),
          const SizedBox(height: AppSpacing.lg),
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: InlineStat(
                  label: lang.distance,
                  value: f.oneDecimal(week.totalKm),
                  unit: lang.unitKm,
                ),
              ),
              Expanded(
                child: InlineStat(
                  label: lang.historyTrips,
                  value: f.integer(week.tripCount),
                ),
              ),
              Expanded(
                child: InlineStat(
                  label: lang.historyDrivingTime,
                  value: f.duration(week.drivingTime),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
