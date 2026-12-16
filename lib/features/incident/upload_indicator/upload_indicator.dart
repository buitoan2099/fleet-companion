import 'dart:async';

import 'package:fleet_companion/features/incident/upload_indicator/bloc/upload_indicator_cubit.dart';
import 'package:fleet_companion/features/incident/upload_indicator/popup/upload_incidents_sheet.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Nút tròn nổi khi còn file bằng chứng đang tải / lỗi – đặt trong khung tab
/// (`app/router` ghép vào `AdaptiveScaffold`). Bấm → màn Ghi nhận sự cố của sự
/// cố (1 sự cố) hoặc danh sách sự cố (≥ 2, [UploadIncidentsSheet]). Tải xong →
/// dấu tích xanh, nằm yên; chạm → danh sách sự cố vừa tải + nút "Ẩn".
class UploadIndicator extends StatelessWidget {
  const UploadIndicator({super.key});

  static const size = 52.0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UploadIndicatorCubit, UploadIndicatorState>(
      builder: (context, state) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: switch (state) {
          UploadIndicatorActive(
            :final summary,
            :final incidents,
            :final progress,
          ) =>
            _Button(
              key: const ValueKey('upload'),
              summary: summary,
              incidents: incidents,
              progress: progress,
            ),
          UploadIndicatorDone(:final incidents) => _DoneButton(
            key: const ValueKey('done'),
            incidents: incidents,
          ),
          UploadIndicatorHidden() => const SizedBox.shrink(
            key: ValueKey('none'),
          ),
        },
      ),
    );
  }
}

/// Khung tròn 52 dùng chung: nền `surface`, viền, bóng, vùng bấm đủ 52.
class _Circle extends StatelessWidget {
  const _Circle({required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      shape: CircleBorder(side: BorderSide(color: colors.outline)),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(4), child: child),
      ),
    );
  }
}

/// Tải xong: vòng đầy + dấu tích màu success. Chạm → sheet (sự cố vừa tải +
/// nút "Ẩn", dù chỉ 1 sự cố); mở sự cố không ẩn nút.
class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.incidents, super.key});

  final List<UploadRow> incidents;

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.success;
    return Semantics(
      button: true,
      label: context.lang.uploadIndicatorDone,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: UploadIndicator.size,
        child: _Circle(
          onTap: () => unawaited(_openIncident(context, incidents, done: true)),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: 1,
                  strokeWidth: 3,
                  color: color,
                ),
              ),
              AppIcon(AppIcons.check, size: 22, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({
    required this.summary,
    required this.incidents,
    required this.progress,
    super.key,
  });

  final UploadSummary summary;

  /// % cả đợt (xem [UploadIndicatorActive.progress]).
  final double progress;

  /// Cả đợt (gồm sự cố đã xong) – một sự cố thì mở thẳng, nhiều thì sheet.
  final List<UploadRow> incidents;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final hasError = summary.activeCount == 0 && summary.errorCount > 0;
    final color = hasError ? colors.error : colors.primary;
    final count = hasError ? summary.errorCount : summary.activeCount;
    final percent = (progress * 100).floor();
    return Semantics(
      button: true,
      label: hasError
          ? lang.uploadIndicatorErrors(count)
          : lang.uploadIndicatorActive(count, percent),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: UploadIndicator.size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Positioned.fill: không có thì Material co theo nội dung (30 px).
            Positioned.fill(
              child: _Circle(
                onTap: incidents.isEmpty
                    ? null
                    : () => unawaited(
                        _openIncident(context, incidents, done: false),
                      ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: hasError ? 1 : progress),
                        duration: const Duration(milliseconds: 300),
                        builder: (context, v, _) => CircularProgressIndicator(
                          value: v,
                          strokeWidth: 3,
                          color: color,
                          backgroundColor: color.withValues(alpha: 0.15),
                        ),
                      ),
                    ),
                    if (hasError)
                      AppIcon(AppIcons.alertTriangle, size: 22, color: color)
                    else
                      _RisingArrow(color: color),
                  ],
                ),
              ),
            ),
            if (count >= 2)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: context.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Mũi tên trượt lên 6 px + mờ dần, lặp 1200 ms. Tắt khi người dùng giảm
/// chuyển động (`MediaQuery.disableAnimations`).
class _RisingArrow extends StatefulWidget {
  const _RisingArrow({required this.color});

  final Color color;

  @override
  State<_RisingArrow> createState() => _RisingArrowState();
}

class _RisingArrowState extends State<_RisingArrow>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = AppIcon(AppIcons.upload, size: 22, color: widget.color);
    return AnimatedBuilder(
      animation: _controller,
      child: icon,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Opacity(
          opacity: 1 - t,
          child: Transform.translate(offset: Offset(0, -6 * t), child: child),
        );
      },
    );
  }
}

/// Chọn sự cố: đang tải 1 sự cố → mở thẳng; ≥ 2 hoặc [done] → sheet (sheet
/// "xong" có nút "Ẩn"). Mở sự cố không đổi trạng thái nút.
Future<void> _openIncident(
  BuildContext context,
  List<UploadRow> incidents, {
  required bool done,
}) async {
  final id = incidents.length == 1 && !done
      ? incidents.single.incidentId
      : await UploadIncidentsSheet.show(context);
  if (id == null || !context.mounted) return;
  unawaited(context.push(RoutePaths.incident(id)));
}
