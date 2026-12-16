import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/onboarding/bloc/location_permission_cubit.dart';
import 'package:fleet_companion/features/onboarding/location_permission_page.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/location/location.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCubit extends MockCubit<LocationPermissionState>
    implements LocationPermissionCubit;

LocationPermissionState _state(
  LocationAccess access, {
  bool precise = true,
  bool service = true,
}) => LocationPermissionState(
  permission: LocationPermission(
    access: access,
    precise: precise,
    serviceEnabled: service,
  ),
);

void main() {
  late _MockCubit cubit;

  setUp(() {
    cubit = _MockCubit();
    when(() => cubit.check()).thenAnswer((_) async {});
    when(() => cubit.next()).thenAnswer((_) async => false);
    when(() => cubit.openSettings()).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, LocationPermissionState state) async {
    when(() => cubit.state).thenReturn(state);
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<LocationPermissionCubit>.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LocationPermissionPage(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('mở màn → đọc quyền', (tester) async {
    await pump(tester, const LocationPermissionState());
    verify(() => cubit.check()).called(1);
  });

  testWidgets('chưa đọc xong quyền → "Continue" bị khoá', (tester) async {
    await pump(tester, const LocationPermissionState());
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('có whenInUse → bước 1 "Allowed", bấm Continue gọi next', (
    tester,
  ) async {
    await pump(tester, _state(LocationAccess.whenInUse));

    expect(find.text('Allowed'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    verify(() => cubit.next()).called(1);
  });

  testWidgets('deniedForever → chỉ còn "Open Settings" (nút chính)', (
    tester,
  ) async {
    await pump(tester, _state(LocationAccess.deniedForever));

    expect(find.text('Continue'), findsNothing);
    expect(find.text('Denied – open Settings to enable'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Open Settings'));
    verify(() => cubit.openSettings()).called(1);
  });

  testWidgets('GPS tắt + vị trí gần đúng → 2 chip cảnh báo', (tester) async {
    await pump(
      tester,
      _state(LocationAccess.whenInUse, precise: false, service: false),
    );

    await tester.scrollUntilVisible(
      find.text('Precise location is off'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Location services are off'), findsOneWidget);
    expect(find.text('Precise location is off'), findsOneWidget);
  });

  testWidgets('đọc quyền lỗi vẫn hiện màn (không kẹt)', (tester) async {
    await pump(
      tester,
      const LocationPermissionState(failure: NativeFailure('x')),
    );
    expect(find.text('Allow location access'), findsOneWidget);
  });

  testWidgets('Android → có bước Thông báo', (tester) async {
    await pump(tester, _state(LocationAccess.always));
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('iOS → ẩn bước Thông báo (không cần cho ghi chuyến)', (
    tester,
  ) async {
    await pump(
      tester,
      _state(LocationAccess.always).copyWith(notificationStepEnabled: false),
    );
    expect(find.text('Notifications'), findsNothing);
  });
}
