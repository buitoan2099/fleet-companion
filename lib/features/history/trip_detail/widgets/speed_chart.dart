import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:flutter/material.dart';

/// Tốc độ theo thời gian (km/h): trục Y 3 vạch, trục X 4 mốc giờ, đường "max"
/// nét đứt, chạm → "17:58 · 54 km/h".
///
/// Chuyến dài: chụm 2 ngón phóng to **chỉ trục thời gian** (trục km/h giữ
/// nguyên để vẫn so được với vạch max), kéo ngang để xem; mốc giờ dày lên theo
/// mức phóng. Đã phóng → nút "Đặt lại".
class SpeedChart extends StatefulWidget {
  const SpeedChart({required this.samples, this.maxKmh, super.key});

  /// ≥ 2 mốc, theo thời gian.
  final List<SpeedSample> samples;
  final double? maxKmh;

  static const height = 128.0;

  /// Trần trục Y: bội số 20 (≤ 80) hoặc 40 gần nhất phía trên.
  static double axisMax(double maxKmh) {
    final step = maxKmh <= 80 ? 20 : 40;
    return math.max(step, (maxKmh / step).ceil() * step).toDouble();
  }

  /// Mức phóng tối đa: ~12 mốc tốc độ trên một màn khi phóng hết, trần 10×.
  /// Chuyến ngắn (≤ 12 mốc) → 1 = không phóng.
  static double maxScaleFor(int samples) =>
      (samples / 12).clamp(1, 10).toDouble();

  @override
  State<SpeedChart> createState() => _SpeedChartState();
}

class _SpeedChartState extends State<SpeedChart> {
  final _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxScale = SpeedChart.maxScaleFor(widget.samples.length);
    if (maxScale <= 1) return _chart(context, 1, zoomable: false);
    final lang = context.lang;
    final small = context.textTheme.bodySmall?.copyWith(
      color: context.appColors.textMuted,
    );
    return ListenableBuilder(
      listenable: _transform,
      builder: (context, _) {
        final scale = _transform.value.getMaxScaleOnAxis();
        final zoomed = scale > 1.01;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _chart(context, scale, zoomable: true, maxScale: maxScale),
            Row(
              children: [
                Expanded(
                  child: Text(lang.tripDetailChartZoomHint, style: small),
                ),
                // Giữ chiều cao cố định → bật / tắt nút không làm card nhảy.
                SizedBox(
                  height: 40,
                  child: zoomed
                      ? TextButton(
                          onPressed: () =>
                              _transform.value = Matrix4.identity(),
                          child: Text(lang.tripDetailChartReset),
                        )
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _chart(
    BuildContext context,
    double scale, {
    required bool zoomable,
    double maxScale = 1,
  }) {
    final samples = widget.samples;
    final maxKmh = widget.maxKmh;
    final f = AppFormat.of(context);
    final colors = context.appColors;
    final axis = context.textTheme.bodySmall?.copyWith(
      fontSize: 10,
      color: colors.textMuted,
    );
    final start = samples.first.at;
    double minutesOf(DateTime t) => t.difference(start).inMilliseconds / 60000;
    final totalMin = math.max(minutesOf(samples.last.at), 1).toDouble();
    final peak = maxKmh ?? samples.map((s) => s.kmh).reduce(math.max);
    final top = SpeedChart.axisMax(peak);

    return SizedBox(
      height: SpeedChart.height,
      child: LineChart(
        transformationConfig: zoomable
            ? FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
                maxScale: maxScale,
                transformationController: _transform,
              )
            : const FlTransformationConfig(),
        LineChartData(
          minX: 0,
          maxX: totalMin,
          minY: 0,
          maxY: top,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: top / 2,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: colors.outline, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: top / 2,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(f.integer(value), style: axis),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 20,
                // ~4 mốc trên phần đang thấy: đầu, 2 mốc giữa, cuối.
                interval: totalMin / 3 / scale,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                  child: Text(
                    f.time(
                      start.add(
                        Duration(milliseconds: (value * 60000).round()),
                      ),
                    ),
                    style: axis,
                  ),
                ),
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (maxKmh case final max?)
                HorizontalLine(
                  y: max,
                  color: colors.error.withValues(alpha: 0.7),
                  strokeWidth: 1,
                  dashArray: const [6, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    style: axis?.copyWith(color: colors.error),
                    labelResolver: (_) => f.lang.tripDetailMaxLine(max.round()),
                  ),
                ),
            ],
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => colors.surface,
              tooltipBorder: BorderSide(color: colors.outline),
              tooltipBorderRadius: BorderRadius.circular(8),
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    '${f.time(start.add(Duration(milliseconds: (s.x * 60000).round())))}'
                    ' · ${f.lang.speedKmh(s.y.round())}',
                    context.textTheme.bodySmall!.copyWith(color: colors.text),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final s in samples) FlSpot(minutesOf(s.at), s.kmh)],
              isCurved: true,
              preventCurveOverShooting: true,
              color: colors.primary,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: colors.primary.withValues(alpha: 0.18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
