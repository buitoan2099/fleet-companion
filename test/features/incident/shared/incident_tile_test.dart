import 'package:fleet_companion/features/incident/shared/incident_tile.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  final at = DateTime.utc(2026, 12, 11, 2, 15);
  Incident incident(String id, {bool submitted = true}) => Incident(
    id: id,
    type: IncidentType.other,
    occurredAt: at,
    submittedAt: submitted ? at : null,
  );

  Future<void> pump(WidgetTester tester, List<IncidentOverview> items) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: ListView(
              children: [for (final i in items) IncidentTile(item: i)],
            ),
          ),
        ),
        GoRoute(
          path: '/incident/:id',
          builder: (_, s) => Text('incident ${s.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('chip theo trạng thái, đếm file; bấm → màn sự cố', (
    tester,
  ) async {
    await pump(tester, [
      IncidentOverview(incident: incident('draft', submitted: false)),
      IncidentOverview(incident: incident('up'), fileCount: 2, activeCount: 1),
      IncidentOverview(incident: incident('err'), fileCount: 1, errorCount: 1),
      IncidentOverview(incident: incident('done'), fileCount: 3),
    ]);

    expect(find.text('Not sent'), findsOneWidget);
    expect(find.text('Uploading'), findsOneWidget);
    expect(find.text('1 failed'), findsOneWidget);
    expect(find.text('Sent'), findsOneWidget);
    expect(find.text('No evidence'), findsOneWidget);
    expect(find.text('3 evidence files'), findsOneWidget);

    await tester.tap(find.text('3 evidence files'));
    await tester.pumpAndSettle();
    expect(find.text('incident done'), findsOneWidget);
  });
}
