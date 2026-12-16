import 'dart:async';

import 'package:fleet_companion/features/splash/bloc/splash_cubit.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/responsive/window_size.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Màn splash (route đầu tiên). [SplashCubit] được cấp và `start()` ở router.
///
/// Nền `surface` + logo 192 ở giữa – **giống splash native** (cùng màu, cùng
/// chỗ) → từ splash native sang không thấy nháy. Chờ quá [loadingDelay] → vòng
/// xoay hiện dần và logo "thở" nhẹ; khởi động nhanh thì không thấy loading.
/// Lỗi / chậm → toast phía trên, vòng xoay vẫn chạy (cubit tự thử lại).
/// Hết lượt thử ([SplashFailed]) → thay vòng xoay bằng thông báo + nút "Thử lại".
class SplashPage extends StatefulWidget {
  const SplashPage({
    this.loadingDelay = const Duration(milliseconds: 400),
    super.key,
  });

  final Duration loadingDelay;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const _logoSize = 192.0;

  /// Logo co giãn 1.0 ↔ 0.94, mỗi chiều 900 ms.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: 0.94,
  ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

  Timer? _timer;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.loadingDelay, () {
      if (!mounted) return;
      setState(() => _loading = true);
      // Người dùng bật "Giảm chuyển động" → logo đứng yên.
      if (!MediaQuery.disableAnimationsOf(context)) {
        _pulse.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _onState(BuildContext context, SplashState state) {
    final lang = context.lang;
    switch (state) {
      case SplashReady():
        // Router tự chuyển sang đăng nhập nếu chưa có phiên.
        context.go(RoutePaths.dashboard);
      case SplashSlow():
        AppToast.show(context, title: lang.splashSlow, tone: Tone.warning);
      case SplashRetrying(:final failure):
        AppToast.show(
          context,
          title: failure.message(context),
          // message: lang.splashRetrying,
          tone: Tone.error,
        );
      // Hết lượt tự thử → hiện ngay trên màn (khối lỗi + nút), không toast.
      case SplashLoading() || SplashFailed():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lang = context.lang;
    return BlocListener<SplashCubit, SplashState>(
      listener: _onState,
      child: Scaffold(
        backgroundColor: colors.surface,
        body: Stack(
          children: [
            Center(
              child: ScaleTransition(
                scale: _scale,
                child: Image.asset(
                  AppImages.splashLogo,
                  width: _logoSize,
                  height: _logoSize,
                  semanticLabel: lang.appTitle,
                ),
              ),
            ),
            // Ngay dưới logo (Center + padding-top = lệch xuống nửa padding).
            // Lớp riêng → vòng xoay / khối lỗi hiện ra không đẩy logo.
            Center(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: _logoSize + AppSpacing.xxxl * 2,
                ),
                child: BlocBuilder<SplashCubit, SplashState>(
                  buildWhen: (a, b) =>
                      (a is SplashFailed) != (b is SplashFailed),
                  builder: (context, state) => switch (state) {
                    SplashFailed(:final failure) => _FailedView(
                      message: failure.message(context),
                      onRetry: () =>
                          unawaited(context.read<SplashCubit>().retry()),
                    ),
                    _ => AnimatedOpacity(
                      opacity: _loading ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: SizedBox.square(
                        dimension: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          strokeCap: StrokeCap.round,
                          color: colors.primary,
                          semanticsLabel: lang.commonLoading,
                        ),
                      ),
                    ),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hết lượt tự thử: thông báo lỗi + nút phụ "Thử lại" (không
/// icon vì logo đã ở ngay trên).
class _FailedView extends StatelessWidget {
  const _FailedView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ContentWidth.message),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.lg,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.appColors.textMuted,
              ),
            ),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(context.lang.commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}
