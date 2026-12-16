import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:flutter/material.dart';

/// Thanh tiến độ cao 6, bo 6, nền `surfaceHigh`; đổi giá trị nội suy 300 ms.
/// [value] `null` = chạy liên tục (chưa biết %, vd đang tính hash).
class ProgressBar extends StatelessWidget {
  const ProgressBar({required this.value, this.tone = Tone.primary, super.key});

  final double? value;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final background = context.appColors.surfaceHigh;
    final color = tone.foreground(context);
    Widget bar(double? v) => ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: v,
        minHeight: 6,
        backgroundColor: background,
        color: color,
      ),
    );
    final value = this.value;
    if (value == null) return bar(null);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0, 1)),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, v, _) => bar(v),
    );
  }
}
