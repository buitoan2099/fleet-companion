import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/login/bloc/login_cubit.dart';
import 'package:fleet_companion/features/login/widgets/pending_accounts_dialog.dart';
import 'package:fleet_companion/modules/auth/auth.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/responsive/window_size.dart';
import 'package:fleet_companion/shared/ui/widgets/app_text_field.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Màn Đăng nhập. [LoginCubit] được cấp ở router.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<LoginCubit>();
      final state = cubit.state;
      // Bị đăng xuất ngoài ý muốn (phiên hết hạn) → báo một lần.
      if (state.failure case final failure?) _showError(context, failure);
      // Đã bật sinh trắc học → tự hiện hộp thoại quét ngay khi mở app.
      if (state.biometricKind != null) {
        unawaited(cubit.unlockWithBiometrics(context.lang.authBiometricReason));
      }
      // Danh sách đã đọc xong trước khi listener kịp nghe.
      if (state.pendingAccounts.isNotEmpty) unawaited(_promptPending());
    });
  }

  /// Còn dữ liệu chưa gửi của tài khoản khác → hỏi đăng nhập hay huỷ. Huỷ mà
  /// không xác nhận lần hai → hỏi lại từ đầu.
  Future<void> _promptPending() async {
    final cubit = context.read<LoginCubit>();
    while (true) {
      final accounts = cubit.state.pendingAccounts;
      if (accounts.isEmpty || !mounted) return;
      final choice = await PendingAccountsDialog.show(context, accounts);
      if (choice == PendingAccountsChoice.signIn) {
        cubit.prefillAccount(accounts.first);
        return;
      }
      if (choice != PendingAccountsChoice.discard || !mounted) return;
      if (await PendingAccountsDialog.confirmDiscard(context)) {
        await cubit.discardPending();
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LoginCubit, LoginState>(
          listenWhen: (prev, curr) =>
              curr.failure != null && prev.failure != curr.failure,
          listener: (context, state) => _showError(
            context,
            state.failure!,
            // 401 lúc bấm Đăng nhập = sai thông tin (khác 401 do phiên hết hạn).
            loginAttempt: true,
          ),
        ),
        BlocListener<LoginCubit, LoginState>(
          listenWhen: (prev, curr) =>
              prev.pendingAccounts.isEmpty && curr.pendingAccounts.isNotEmpty,
          listener: (_, _) => unawaited(_promptPending()),
        ),
        BlocListener<LoginCubit, LoginState>(
          listenWhen: (prev, curr) => !prev.discarded && curr.discarded,
          listener: (context, _) => AppToast.show(
            context,
            title: context.lang.pendingAccountsDiscarded,
            tone: Tone.success,
          ),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              // Form đọc: tối đa 480 trên màn rộng.
              constraints: const BoxConstraints(maxWidth: ContentWidth.form),
              // Không còn ghi chú dính đáy → không cần IntrinsicHeight/minHeight;
              // cuộn được khi bàn phím mở.
              child: const SingleChildScrollView(
                // Kéo cuộn cũng tắt bàn phím.
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                child: _LoginForm(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _showError(
    BuildContext context,
    Failure failure, {
    bool loginAttempt = false,
  }) {
    final lang = context.lang;
    final message = loginAttempt && failure is UnauthorizedFailure
        ? lang.authInvalidCredentials
        : failure.message(context);
    AppToast.show(context, title: message, tone: Tone.error);
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm();

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        final cubit = context.read<LoginCubit>();
        final locked = state.lockedUser;
        final kind = state.biometricKind;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xl,
          children: [
            const SizedBox(height: AppSpacing.xl), // + spacing 20 = top 40
            const _Logo(),
            Column(
              spacing: 6,
              children: [
                Text(
                  lang.appTitle,
                  style: text.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                Text(
                  locked == null
                      ? lang.authTagline
                      : lang.authHello(locked.name),
                  style: text.bodyMedium?.copyWith(color: colors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [
                  if (locked == null)
                    AppTextField(
                      // Điền sẵn từ hộp thoại tài khoản khác → dựng lại ô.
                      key: ValueKey(state.phonePrefill),
                      label: lang.authPhoneLabel,
                      hint: lang.authPhoneHint,
                      icon: AppIcons.phone,
                      initialValue: state.phone,
                      enabled: !state.submitting,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      errorText: state.phoneInvalid
                          ? lang.authPhoneInvalid
                          : null,
                      onChanged: cubit.phoneChanged,
                    )
                  else
                    _LockedAccount(phone: locked.phone),
                  AppTextField(
                    label: lang.authPasswordLabel,
                    hint: lang.authPasswordHint,
                    icon: AppIcons.lock,
                    obscure: true,
                    toggleLabels: (
                      lang.authShowPassword,
                      lang.authHidePassword,
                    ),
                    enabled: !state.submitting,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onChanged: cubit.passwordChanged,
                    onSubmitted: (_) => cubit.submit(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => AppToast.show(
                        context,
                        title: lang.authForgotPasswordUnavailable,
                      ),
                      child: Text(
                        lang.authForgotPassword,
                        style: text.labelLarge?.copyWith(
                          fontSize: 13,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: state.canSubmit ? cubit.submit : null,
                // Loading toàn app do LoginCubit bật, nút chỉ bị disable.
                child: Text(lang.authSignIn),
              ),
            ),
            if (kind != null) ...[
              _OrDivider(label: lang.commonOr),
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: state.submitting
                      ? null
                      : () => cubit.unlockWithBiometrics(
                          lang.authBiometricReason,
                        ),
                  icon: AppIcon(
                    kind == BiometricKind.face
                        ? AppIcons.faceId
                        : AppIcons.fingerprint,
                    size: 20,
                    color: colors.text,
                  ),
                  label: Text(
                    lang.authSignInWith(
                      kind == BiometricKind.face
                          ? lang.authBiometricFace
                          : lang.authBiometricFingerprint,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: state.submitting ? null : cubit.useAnotherAccount,
                child: Text(lang.authOtherAccount),
              ),
            ],
            const SizedBox(height: AppSpacing.xl), // + spacing 20 = đáy 40
          ],
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(22),
        ),
        child: AppIcon(AppIcons.car, size: 38, color: colors.onPrimary),
      ),
    );
  }
}

/// SĐT của phiên đang khoá, che giữa: 090****567.
class _LockedAccount extends StatelessWidget {
  const _LockedAccount({required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final masked = phone.length == 10
        ? '${phone.substring(0, 3)}****${phone.substring(7)}'
        : phone;
    return Row(
      spacing: 10,
      children: [
        AppIcon(AppIcons.phone, size: 20, color: colors.textMuted),
        Text(masked, style: context.textTheme.bodyLarge),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(child: Divider(height: 1, color: colors.outline)),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: colors.textMuted,
          ),
        ),
        Expanded(child: Divider(height: 1, color: colors.outline)),
      ],
    );
  }
}
