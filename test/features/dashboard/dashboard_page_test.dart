import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/features/dashboard/bloc/dashboard_cubit.dart';
import 'package:fleet_companion/features/dashboard/dashboard_page.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDashboardCubit extends MockCubit<DashboardState>
    implements DashboardCubit;

const _info = VehicleInfo(
  vin: 'MHFXW42G8M4000001',
  model: 'Toyota Vios',
  plate: '51H-123.45',
  fuelCapacityL: 42,
);

void main() {
  late _MockDashboardCubit cubit;

  setUp(() {
    cubit = _MockDashboardCubit();
    when(() => cubit.driverName).thenReturn('Toàn');
  });

  // Chip "Đã kết nối" nhấp nháy lặp vô hạn → dùng pump(), không pumpAndSettle.
  Future<void> pump(WidgetTester tester, DashboardState state) async {
    tester.view.physicalSize = const Size(1770, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      BlocProvider<DashboardCubit>.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DashboardPage(),
        ),
      ),
    );
  }

  testWidgets('đã kết nối: lời chào, tên xe, chip nhấp nháy; không AppBar', (
    tester,
  ) async {
    await pump(
      tester,
      const DashboardState.connected(
        source: VehicleSourceType.simulator,
        info: _info,
      ),
    );
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Hi, Toàn'), findsOneWidget);
    expect(find.text('Toyota Vios · 51H-123.45'), findsOneWidget);
    final chip = tester.widget<StatusChip>(find.byType(StatusChip));
    expect(chip.label, 'Connected · Simulator');
    expect(chip.pulse, isTrue);
  });

  testWidgets('mất kết nối: chip "Disconnected", không nhấp nháy', (
    tester,
  ) async {
    await pump(
      tester,
      const DashboardState.lost(
        source: VehicleSourceType.simulator,
        info: _info,
      ),
    );
    final chip = tester.widget<StatusChip>(find.byType(StatusChip));
    expect(chip.label, 'Disconnected');
    expect(chip.pulse, isFalse);
  });

  testWidgets('chưa kết nối: lời chào + tên màn, không chip', (tester) async {
    await pump(tester, const DashboardState.disconnected());
    expect(find.text('Hi, Toàn'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.byType(StatusChip), findsNothing);
  });
}
