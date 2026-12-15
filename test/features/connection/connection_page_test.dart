import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/features/connection/bloc/connection_cubit.dart';
import 'package:fleet_companion/features/connection/pages/connection_page.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockConnectionCubit extends MockCubit<ConnectionScreenState>
    implements ConnectionCubit;

const _obd = BleDevice(id: 'A', name: 'OBDII', rssi: -60, likelyObd: true);
const _phone = BleDevice(id: 'B', name: 'Mi Band', rssi: -70);

void main() {
  late _MockConnectionCubit cubit;

  setUp(() {
    cubit = _MockConnectionCubit();
    when(() => cubit.scan()).thenAnswer((_) async {});
    when(() => cubit.openSettings()).thenAnswer((_) async {});
    when(() => cubit.allowBluetooth()).thenAnswer((_) async {});
    when(() => cubit.checkBluetooth()).thenAnswer((_) async {});
    when(() => cubit.connect()).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, ConnectionScreenState state) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      BlocProvider<ConnectionCubit>.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ConnectionPage(),
        ),
      ),
    );
  }

  FilledButton connectButton(WidgetTester tester) => tester.widget(
    find.ancestor(
      of: find.text('Connect'),
      matching: find.byWidgetPredicate((w) => w is FilledButton),
    ),
  );

  testWidgets('Bluetooth tắt → "Bluetooth is off" + Mở Cài đặt', (
    tester,
  ) async {
    await pump(
      tester,
      const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.off,
      ),
    );
    expect(find.text('Bluetooth is off'), findsOneWidget);
    await tester.tap(find.text('Open Settings'));
    verify(() => cubit.openSettings()).called(1);
  });

  testWidgets('chưa có quyền → nút Cho phép', (tester) async {
    await pump(
      tester,
      const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.unauthorized,
      ),
    );
    await tester.tap(find.text('Allow'));
    verify(() => cubit.allowBluetooth()).called(1);
  });

  testWidgets('đang quét, chưa thấy gì → vòng xoay + "Searching…"', (
    tester,
  ) async {
    await pump(
      tester,
      const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.on,
        scanning: true,
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Searching for devices…'), findsOneWidget);
    expect(find.text('No devices found'), findsNothing);
  });

  testWidgets('quét xong không thấy gì → EmptyState + Quét lại', (
    tester,
  ) async {
    await pump(
      tester,
      const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.on,
      ),
    );
    expect(find.text('No devices found'), findsOneWidget);
    await tester.tap(find.text('Scan again'));
    verify(() => cubit.scan()).called(1);
  });

  testWidgets('đang quét: thanh tiến trình, nhóm OBD, "Thiết bị khác" thu gọn; '
      'chưa chọn → nút Kết nối khoá', (tester) async {
    await pump(
      tester,
      const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.on,
        scanning: true,
        devices: [_phone, _obd],
      ),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('OBD readers'), findsOneWidget);
    expect(find.text('OBDII'), findsOneWidget);
    expect(find.text('Mi Band'), findsNothing);
    expect(find.text('Scan again'), findsNothing); // đang quét
    expect(connectButton(tester).onPressed, isNull);

    await tester.tap(find.text('Other devices (1)'));
    await tester.pump();
    expect(find.text('Mi Band'), findsOneWidget);
  });

  testWidgets('đã chọn thiết bị → bấm Kết nối', (tester) async {
    await pump(
      tester,
      const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.on,
        devices: [_obd],
        selectedDeviceId: 'A',
      ),
    );
    await tester.tap(find.text('Connect'));
    verify(() => cubit.connect()).called(1);
  });

  testWidgets('thiết bị đã dùng nhưng không ở gần → vẫn hiện, "Not in range"', (
    tester,
  ) async {
    await pump(
      tester,
      const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.on,
        lastDevice: (id: 'Z', name: 'My OBD'),
      ),
    );
    expect(find.text('Used before'), findsOneWidget);
    expect(find.text('My OBD'), findsOneWidget);
    expect(find.text('Not in range'), findsOneWidget);
    expect(find.text('No devices found'), findsNothing);
  });
}
