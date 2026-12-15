import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/login/bloc/login_cubit.dart';
import 'package:fleet_companion/features/login/pages/login_page.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/auth/auth.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:fleet_companion/shared/loading/bloc/loading_cubit.dart';
import 'package:fleet_companion/shared/loading/loading_controller.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements AuthRepository;

class _MockSync extends Mock implements SyncRepository;

const _binh = AuthUser(id: 'u2', phone: '0912345678', name: 'Bình');

void main() {
  late _MockAuth auth;
  late _MockSync sync;

  setUp(() {
    auth = _MockAuth();
    sync = _MockSync();
    when(() => auth.session).thenReturn(const AuthSession.signedOut());
    when(() => auth.knownUser('u2')).thenReturn(_binh);
    when(() => sync.pendingByOwner()).thenAnswer(
      (_) async =>
          const Ok([PendingOwner(ownerId: 'u2', trips: 2, incidents: 1)]),
    );
    when(() => sync.discardOwner(any()))
        .thenAnswer((_) async => const Ok(unit));
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final loading = LoadingController(LoadingCubit());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider(
          create: (_) => LoginCubit(auth, sync, loading),
          child: const LoginPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('còn dữ liệu của tài khoản khác → hộp thoại tên, SĐT, số mục', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Unsent data from another account'), findsOneWidget);
    expect(find.text('Bình · 0912345678'), findsOneWidget);
    expect(find.text('2 trips · 1 incidents'), findsOneWidget);
  });

  testWidgets('không còn gì → không hiện hộp thoại', (tester) async {
    when(() => sync.pendingByOwner()).thenAnswer((_) async => const Ok([]));
    await pump(tester);
    expect(find.text('Unsent data from another account'), findsNothing);
  });

  testWidgets('Đăng nhập → đóng, điền sẵn SĐT', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in').last);
    await tester.pumpAndSettle();
    expect(find.text('Unsent data from another account'), findsNothing);
    expect(find.widgetWithText(TextFormField, _binh.phone), findsOneWidget);
    verifyNever(() => sync.discardOwner(any()));
  });

  testWidgets('Huỷ tải lên → xác nhận → xoá', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Cancel upload'));
    await tester.pumpAndSettle();
    expect(find.text('Discard unsent data?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Discard'));
    await tester.pumpAndSettle();
    verify(() => sync.discardOwner('u2')).called(1);
    expect(find.text('Unsent data from another account'), findsNothing);
    expect(find.text('Unsent data discarded'), findsOneWidget);
    // Toast tự tắt sau vài giây.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('Huỷ tải lên rồi không xác nhận → hỏi lại, không xoá', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Cancel upload'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Unsent data from another account'), findsOneWidget);
    verifyNever(() => sync.discardOwner(any()));
  });
}
