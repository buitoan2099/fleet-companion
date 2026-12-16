import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/splash/bloc/splash_cubit.dart';
import 'package:fleet_companion/features/splash/splash_page.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSplashCubit extends MockCubit<SplashState> implements SplashCubit;

void main() {
  late _MockSplashCubit cubit;

  setUp(() {
    cubit = _MockSplashCubit();
    when(cubit.retry).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<SplashCubit>.value(
        value: cubit,
        child: const SplashPage(loadingDelay: Duration.zero),
      ),
    ),
  );

  testWidgets('đang tải → vòng xoay, không có nút Thử lại', (tester) async {
    when(() => cubit.state).thenReturn(const SplashLoading());
    await pump(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('Failed → thông báo + nút Thử lại, bấm gọi retry()', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const SplashFailed(StorageFailure('x')));
    await pump(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Retry'));
    verify(cubit.retry).called(1);
  });
}
