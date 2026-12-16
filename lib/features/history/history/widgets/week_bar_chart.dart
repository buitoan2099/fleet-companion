import 'package:fl_chart/fl_chart.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 7 cột km Thứ Hai → Chủ nhật: số trên đầu cột, nhãn thứ dưới cột, hôm nay
/// màu primary + đậm, ngày chưa tới không cột không số, nhãn mờ; không trục
/// Y, không lưới.
class WeekBarChart extends StatelessWidget {
  const WeekBarChart({required this.week, super.key});

  final WeekStats week;

  static const height = 112.0;

  @override
  Widget build(BuildContext context) {
    final f = AppFormat.of(context);
    final colors = context.appColors;
    final text = context.textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final weekday = DateFormat(f.lang.historyWeekdayFormat, locale);
    final today = week.todayIndex;
    final maxKm = week.dayKm.fold<double>(0, (a, b) => a > b ? a : b);

    String label(int i) {
      final d = week.firstDay;
      return weekday.format(DateTime(d.year, d.month, d.day + i));
    }

    TextStyle? style(int i) => text.labelSmall?.copyWith(
      fontSize: 10,
      fontWeight: i == today ? FontWeight.w700 : FontWeight.w600,
      color: switch (i) {
        _ when i == today => colors.primary,
        _ when i > today => colors.textMuted.withValues(alpha: 0.5),
        _ => colors.textMuted,
      },
    );

    return Semantics(
      label: f.lang.historyChartSemantics(
        f.oneDecimal(week.totalKm),
        week.tripCount,
      ),
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: BarChart(
            BarChartData(
              // Chừa chỗ cho số trên cột cao nhất; tất cả 0 → cột vẫn có trần.
              maxY: maxKm <= 0 ? 1 : maxKm * 1.25,
              alignment: BarChartAlignment.spaceBetween,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                topTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 20,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      return SideTitleWidget(
                        meta: meta,
                        space: 4,
                        child: Text(label(i), style: style(i)),
                      );
                    },
                  ),
                ),
              ),
              // Số km luôn hiện trên đầu cột: dùng tooltip cố định, nền trong.
              barTouchData: BarTouchData(
                enabled: false,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => Colors.transparent,
                  tooltipPadding: EdgeInsets.zero,
                  tooltipMargin: 2,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                      BarTooltipItem(
                        f.integer(rod.toY),
                        style(groupIndex) ?? const TextStyle(),
                      ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < WeekStats.days; i++)
                  BarChartGroupData(
                    x: i,
                    // Ngày chưa tới: không số "0" trên đầu.
                    showingTooltipIndicators: i > today ? const [] : const [0],
                    barRods: [
                      BarChartRodData(
                        toY: week.dayKm[i],
                        width: 28,
                        borderRadius: BorderRadius.circular(6),
                        color: i == today ? colors.primary : colors.surfaceHigh,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
