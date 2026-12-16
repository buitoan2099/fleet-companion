import 'package:fl_chart/fl_chart.dart';
import 'package:fleet_companion/features/history/trip_detail/widgets/speed_chart.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 11, 8);
  List<SpeedSample> samples(int n) => [
    for (var i = 0; i < n; i++)
      SpeedSample(
        at: t0.add(Duration(minutes: i)),
        kmh: (i % 7) * 10.0,
      ),
  ];

  Future<void> pump(WidgetTester tester, int n) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: SpeedChart(samples: samples(n), maxKmh: 60),
        ),
      ),
    ),
  );

  test('maxScaleFor: ngắn → 1, dài → tỉ lệ, trần 10', () {
    expect(SpeedChart.maxScaleFor(10), 1);
    expect(SpeedChart.maxScaleFor(60), 5);
    expect(SpeedChart.maxScaleFor(1000), 10);
  });

  testWidgets('chuyến ngắn → không có gợi ý phóng to', (tester) async {
    await pump(tester, 10);
    expect(find.text('Pinch to zoom, drag to scroll'), findsNothing);
  });

  testWidgets('chuyến dài: chụm phóng to → "Đặt lại" → về như cũ', (
    tester,
  ) async {
    await pump(tester, 120);
    expect(find.text('Pinch to zoom, drag to scroll'), findsOneWidget);
    expect(find.text('Reset zoom'), findsNothing);

    // Hai ngón tách xa nhau theo chiều ngang = phóng to.
    final chart = tester.getRect(find.byType(LineChart));
    final c = chart.center;
    final a = await tester.startGesture(c - const Offset(20, 0));
    final b = await tester.startGesture(c + const Offset(20, 0));
    await tester.pump();
    await a.moveTo(c - const Offset(120, 0));
    await b.moveTo(c + const Offset(120, 0));
    await tester.pump();
    await a.up();
    await b.up();
    await tester.pumpAndSettle();
    expect(find.text('Reset zoom'), findsOneWidget);

    await tester.tap(find.text('Reset zoom'));
    await tester.pumpAndSettle();
    expect(find.text('Reset zoom'), findsNothing);
  });
}
