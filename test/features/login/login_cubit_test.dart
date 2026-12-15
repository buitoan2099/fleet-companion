import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/login/bloc/login_cubit.dart';
import 'package:fleet_companion/features/login/models/pending_account.dart';
import 'package:fleet_companion/modules/auth/auth.dart';
import 'package:fleet_companion/modules/sync/sync.dart';
import 'package:fleet_companion/shared/loading/bloc/loading_cubit.dart';
import 'package:fleet_companion/shared/loading/loading_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements AuthRepository;

class _MockSync extends Mock implements SyncRepository;

const _an = AuthUser(id: 'u1', phone: '0901234567', name: 'An');

void main() {
  late _MockAuth auth;
  late _MockSync sync;
  // Loading thật (không mock): kiểm được bật / tắt qua state của cubit.
  late LoadingCubit loadingCubit;
  late LoadingController loading;

  setUp(() {
    auth = _MockAuth();
    sync = _MockSync();
    when(() => sync.pendingByOwner()).thenAnswer((_) async => const Ok([]));
    loadingCubit = LoadingCubit();
    loading = LoadingController(loadingCubit);
    when(() => auth.session).thenReturn(const AuthSession.signedOut());
    when(
      () => auth.login(
        phone: any(named: 'phone'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Ok(unit));
    when(() => auth.unlockWithBiometrics(reason: any(named: 'reason')))
        .thenAnswer((_) async => const Ok(unit));
    when(() => auth.logout()).thenAnswer((_) async {});
  });

  group('state đầu', () {
    test('phiên locked → điền SĐT, có nút sinh trắc học', () {
      when(() => auth.session).thenReturn(
        const AuthSession.locked(user: _an, kind: BiometricKind.fingerprint),
      );

      final s = LoginCubit(auth, sync, loading).state;

      expect(s.phone, _an.phone);
      expect(s.lockedUser, _an);
      expect(s.biometricKind, BiometricKind.fingerprint);
    });

    test('bị đăng xuất do phiên hết hạn → mang lỗi để báo', () {
      when(
        () => auth.session,
      ).thenReturn(const AuthSession.signedOut(reason: UnauthorizedFailure()));

      expect(
        LoginCubit(auth, sync, loading).state.failure,
        isA<UnauthorizedFailure>(),
      );
    });
  });

  blocTest<LoginCubit, LoginState>(
    'ô trống → không gửi',
    build: () => LoginCubit(auth, sync, loading),
    act: (c) => c.submit(),
    expect: () => <LoginState>[],
    verify: (_) => verifyNever(
      () => auth.login(
        phone: any(named: 'phone'),
        password: any(named: 'password'),
      ),
    ),
  );

  blocTest<LoginCubit, LoginState>(
    'SĐT sai định dạng → hiện lỗi, không gọi API; sửa SĐT → ẩn lỗi',
    build: () => LoginCubit(auth, sync, loading),
    act: (c) async {
      c
        ..phoneChanged('09012')
        ..passwordChanged('123456');
      await c.submit();
      c.phoneChanged('090123');
    },
    skip: 2,
    expect: () => [
      const LoginState(
        phone: '09012',
        password: '123456',
        showPhoneError: true,
      ),
      const LoginState(phone: '090123', password: '123456'),
    ],
    verify: (_) => verifyNever(
      () => auth.login(
        phone: any(named: 'phone'),
        password: any(named: 'password'),
      ),
    ),
  );

  blocTest<LoginCubit, LoginState>(
    'sai mật khẩu → submitting rồi failure',
    setUp: () => when(
      () => auth.login(
        phone: any(named: 'phone'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Err(UnauthorizedFailure())),
    build: () => LoginCubit(auth, sync, loading),
    act: (c) async {
      c
        ..phoneChanged(_an.phone)
        ..passwordChanged('sai');
      await c.submit();
    },
    skip: 2,
    expect: () => [
      LoginState(phone: _an.phone, password: 'sai', submitting: true),
      LoginState(
        phone: _an.phone,
        password: 'sai',
        failure: const UnauthorizedFailure(),
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'bấm Đăng nhập 2 lần liên tiếp → chỉ gọi API 1 lần',
    build: () => LoginCubit(auth, sync, loading),
    act: (c) async {
      c
        ..phoneChanged(_an.phone)
        ..passwordChanged('123456');
      await Future.wait([c.submit(), c.submit()]);
    },
    verify: (_) =>
        verify(() => auth.login(phone: _an.phone, password: '123456'))
            .called(1),
  );

  blocTest<LoginCubit, LoginState>(
    'quét sinh trắc học bị huỷ → không báo lỗi',
    setUp: () {
      when(() => auth.session).thenReturn(
        const AuthSession.locked(user: _an, kind: BiometricKind.face),
      );
      when(() => auth.unlockWithBiometrics(reason: any(named: 'reason')))
          .thenAnswer((_) async => const Err(CancelledFailure()));
    },
    build: () => LoginCubit(auth, sync, loading),
    act: (c) => c.unlockWithBiometrics('r'),
    expect: () => [
      isA<LoginState>().having((s) => s.submitting, 'submitting', true),
      isA<LoginState>()
          .having((s) => s.submitting, 'submitting', false)
          .having((s) => s.failure, 'failure', isNull),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'đăng nhập tài khoản khác → logout, về form trống',
    setUp: () => when(
      () => auth.session,
    ).thenReturn(const AuthSession.locked(user: _an, kind: BiometricKind.face)),
    build: () => LoginCubit(auth, sync, loading),
    act: (c) => c.useAnotherAccount(),
    expect: () => [const LoginState()],
    verify: (_) => verify(() => auth.logout()).called(1),
  );

  group('loading toàn app', () {
    tearDown(() => loadingCubit.close());

    test('submit: bật trong lúc gọi API, tắt khi xong', () async {
      final seen = <bool>[];
      when(
        () => auth.login(
          phone: any(named: 'phone'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {
        seen.add(loadingCubit.state);
        return const Ok(unit);
      });
      final cubit = LoginCubit(auth, sync, loading)
        ..phoneChanged('0901234567')
        ..passwordChanged('123456');

      await cubit.submit();
      expect(seen, [true]);
      expect(loadingCubit.state, isFalse);
      await cubit.close();
    });

    test('submit lỗi → vẫn tắt loading', () async {
      when(
        () => auth.login(
          phone: any(named: 'phone'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Err(UnauthorizedFailure()));
      final cubit = LoginCubit(auth, sync, loading)
        ..phoneChanged('0901234567')
        ..passwordChanged('123456');

      await cubit.submit();
      expect(loadingCubit.state, isFalse);
      await cubit.close();
    });

    test('SĐT sai định dạng → không bật loading', () async {
      final cubit = LoginCubit(auth, sync, loading)
        ..phoneChanged('09012')
        ..passwordChanged('123456');
      final states = <bool>[];
      final sub = loadingCubit.stream.listen(states.add);

      await cubit.submit();
      await sub.cancel();
      expect(states, isEmpty);
      await cubit.close();
    });
  });

  group('dữ liệu chưa gửi của tài khoản khác', () {
    const binh = AuthUser(id: 'u2', phone: '0912345678', name: 'Bình');
    const few = PendingOwner(ownerId: 'u2', trips: 1);
    const many = PendingOwner(ownerId: 'u9', trips: 2, incidents: 3);

    setUp(() {
      when(() => sync.pendingByOwner())
          .thenAnswer((_) async => const Ok([few, many]));
      when(() => auth.knownUser('u2')).thenReturn(binh);
      when(() => auth.knownUser('u9')).thenReturn(null);
      when(() => sync.discardOwner(any()))
          .thenAnswer((_) async => const Ok(unit));
    });

    blocTest<LoginCubit, LoginState>(
      'chưa đăng nhập → đọc danh sách, nhiều mục nhất trước, kèm SĐT / tên',
      build: () => LoginCubit(auth, sync, loading),
      expect: () => [
        const LoginState(
          pendingAccounts: [
            PendingAccount(pending: many),
            PendingAccount(pending: few, user: binh),
          ],
        ),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'phiên đang khoá → không hỏi',
      setUp: () => when(() => auth.session).thenReturn(
        const AuthSession.locked(user: _an, kind: BiometricKind.face),
      ),
      build: () => LoginCubit(auth, sync, loading),
      expect: () => const <LoginState>[],
      verify: (_) => verifyNever(() => sync.pendingByOwner()),
    );

    blocTest<LoginCubit, LoginState>(
      'lỗi đọc DB → không hỏi',
      setUp: () =>
          when(() => sync.pendingByOwner())
              .thenAnswer((_) async => const Err(StorageFailure())),
      build: () => LoginCubit(auth, sync, loading),
      expect: () => const <LoginState>[],
    );

    blocTest<LoginCubit, LoginState>(
      'Đăng nhập → điền SĐT của tài khoản, dựng lại ô SĐT',
      build: () => LoginCubit(auth, sync, loading),
      act: (cubit) async {
        await pumpEventQueue();
        cubit.prefillAccount(cubit.state.pendingAccounts.last);
      },
      skip: 1,
      expect: () => [
        isA<LoginState>()
            .having((s) => s.phone, 'phone', binh.phone)
            .having((s) => s.phonePrefill, 'phonePrefill', 1),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'Huỷ tải lên → xoá dữ liệu mọi tài khoản trong danh sách, báo đã xoá',
      build: () => LoginCubit(auth, sync, loading),
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.discardPending();
      },
      skip: 2, // danh sách + submitting
      expect: () => [
        isA<LoginState>()
            .having((s) => s.pendingAccounts, 'pendingAccounts', isEmpty)
            .having((s) => s.discarded, 'discarded', isTrue)
            .having((s) => s.submitting, 'submitting', isFalse),
      ],
      verify: (_) {
        verify(() => sync.discardOwner('u2')).called(1);
        verify(() => sync.discardOwner('u9')).called(1);
        expect(loadingCubit.state, isFalse);
      },
    );

    blocTest<LoginCubit, LoginState>(
      'xoá lỗi → giữ danh sách, mang lỗi để báo',
      setUp: () =>
          when(() => sync.discardOwner(any()))
              .thenAnswer((_) async => const Err(StorageFailure())),
      build: () => LoginCubit(auth, sync, loading),
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.discardPending();
      },
      skip: 2,
      expect: () => [
        isA<LoginState>()
            .having((s) => s.pendingAccounts, 'pendingAccounts', hasLength(2))
            .having((s) => s.failure, 'failure', isA<StorageFailure>())
            .having((s) => s.discarded, 'discarded', isFalse),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'dùng tài khoản khác (bỏ phiên khoá) → đọc danh sách',
      setUp: () {
        var signedOut = false;
        when(() => auth.session).thenAnswer(
          (_) => signedOut
              ? const AuthSession.signedOut()
              : const AuthSession.locked(user: _an, kind: BiometricKind.face),
        );
        when(() => auth.logout()).thenAnswer((_) async => signedOut = true);
      },
      build: () => LoginCubit(auth, sync, loading),
      act: (cubit) => cubit.useAnotherAccount(),
      expect: () => [
        const LoginState(),
        isA<LoginState>().having(
          (s) => s.pendingAccounts,
          'pendingAccounts',
          hasLength(2),
        ),
      ],
    );
  });
}
