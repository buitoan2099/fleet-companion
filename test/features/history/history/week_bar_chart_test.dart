import 'package:fl_chart/fl_chart.dart';
import 'package:fleet_companion/features/history/history/widgets/week_bar_chart.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('nhãn cố định Mon → Sun; ngày chưa tới không có số', (
    tester,
  ) async {
    // Thứ Tư 09/12/2026: T2 12 km, T4 (hôm nay) 5 km.
    final week = WeekStats(
      firstDay: DateTime(2026, 12, 7),
      dayKm: const [12, 0, 5, 0, 0, 0, 0],
      todayIndex: 2,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: WeekBarChart(week: week)),
      ),
    );
    await tester.pumpAndSettle();

    final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final xs = [for (final l in labels) tester.getCenter(find.text(l)).dx];
    expect(xs, orderedEquals([...xs]..sort()));
    expect(find.text('Today'), findsNothing);

    // Số trên đầu cột (fl_chart vẽ lên canvas → kiểm dữ liệu): T2–T4 có,
    // 4 ngày chưa tới không có.
    final groups = tester
        .widget<BarChart>(find.byType(BarChart))
        .data
        .barGroups;
    expect(
      [for (final g in groups) g.showingTooltipIndicators.isNotEmpty],
      [true, true, true, false, false, false, false],
    );
  });
}
