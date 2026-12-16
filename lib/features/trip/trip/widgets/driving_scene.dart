import 'dart:math' as math;

import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_colors.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Cảnh xe đang chạy: xe đứng yên, mặt đường + cột bên đường trôi về trái.
///
/// Tốc độ trôi theo tốc độ GPS thật (đứng yên → dừng hẳn), đổi mượt chứ không
/// giật khi số mới tới. Một `Ticker` + `CustomPainter` (repaint theo
/// `ValueNotifier`) → chỉ vẽ lại canvas, không rebuild cây widget mỗi frame.
class DrivingScene extends StatefulWidget {
  const DrivingScene({
    required this.speedKmh,
    required this.moving,
    this.height = 140,
    super.key,
  });

  /// `null` = chưa có tín hiệu GPS → trôi chậm (vẫn đang ghi).
  final double? speedKmh;

  /// `false` (gián đoạn) → dừng hẳn, xe màu nhạt.
  final bool moving;

  final double height;

  /// Tốc độ trôi mặt đường (px/s) theo tốc độ xe – đổi số km/h → px/s.
  @visibleForTesting
  static double pixelsPerSecond({
    required double? speedKmh,
    required bool moving,
  }) {
    if (!moving) return 0;
    if (speedKmh == null) return _waitingPx;
    if (speedKmh < 1) return 0; // đứng đèn đỏ: đường đứng yên
    return (speedKmh * 4).clamp(_minPx, _maxPx);
  }

  static const _waitingPx = 40.0;
  static const _minPx = 30.0;
  static const _maxPx = 400.0;

  @override
  State<DrivingScene> createState() => _DrivingSceneState();
}

class _DrivingSceneState extends State<DrivingScene>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  final ValueNotifier<_Frame> _frame = ValueNotifier(const _Frame(0, 0));
  Duration _last = Duration.zero;
  double _offset = 0;
  double _velocity = 0;
  bool _reduceMotion = false;

  double get _target => DrivingScene.pixelsPerSecond(
    speedKmh: widget.speedKmh,
    moving: widget.moving,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(DrivingScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  /// Chạy ticker khi còn chuyển động (đang tăng / giảm tốc cũng tính).
  void _sync() {
    final run = !_reduceMotion && (_target > 0 || _velocity > 0.5);
    if (run && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = _last == Duration.zero
        ? 0.0
        : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    // Tăng / giảm tốc dần (~0,3 s) thay vì nhảy khi GPS báo số mới.
    _velocity += (_target - _velocity) * math.min(1, dt * 3);
    if (_target == 0 && _velocity < 0.5) {
      _velocity = 0;
      _ticker.stop();
    }
    _offset += _velocity * dt;
    _frame.value = _Frame(_offset, _velocity / DrivingScene._maxPx);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const carSize = 64.0;
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ScenePainter(frame: _frame, colors: colors),
                ),
              ),
              // Bánh xe (y 17–19 của khung 24) chạm giữa mặt đường.
              Positioned(
                left: box.maxWidth * 0.32 - carSize / 2,
                top: widget.height * _ScenePainter.roadTop - carSize * 0.62,
                child: ValueListenableBuilder(
                  valueListenable: _frame,
                  // Xe nhún nhẹ khi chạy – độ nhún theo tốc độ.
                  builder: (context, f, child) => Transform.translate(
                    offset: Offset(
                      0,
                      math.sin(f.offset / 9) *
                          1.5 *
                          math.min(1, f.intensity * 4),
                    ),
                    child: child,
                  ),
                  child: AppIcon(
                    AppIcons.car,
                    size: carSize,
                    color: widget.moving ? colors.primary : colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quãng đường đã trôi (px) + cường độ 0..1 (để vẽ vệt gió).
@immutable
class _Frame {
  const _Frame(this.offset, this.intensity);

  final double offset;
  final double intensity;
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({required this.frame, required this.colors})
    : super(repaint: frame);

  final ValueNotifier<_Frame> frame;
  final AppColors colors;

  /// Mép trên / dưới mặt đường theo tỉ lệ chiều cao.
  static const roadTop = 0.58;
  static const roadBottom = 0.92;

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame.value;
    final top = size.height * roadTop;
    final bottom = size.height * roadBottom;

    // Cột bên đường – trôi chậm hơn mặt đường (cảm giác xa gần).
    final post = Paint()..color = colors.outline;
    const postGap = 70.0;
    final postShift = (f.offset * 0.5) % postGap;
    for (var x = -postShift; x < size.width + postGap; x += postGap) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top - 34, 4, 30),
          const Radius.circular(2),
        ),
        post,
      );
    }

    // Mặt đường + 2 mép.
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, bottom),
      Paint()..color = colors.surfaceHigh,
    );
    final edge = Paint()
      ..color = colors.outline
      ..strokeWidth = 2;
    canvas
      ..drawLine(Offset(0, top), Offset(size.width, top), edge)
      ..drawLine(Offset(0, bottom), Offset(size.width, bottom), edge);

    // Vạch giữa đường.
    const dash = 24.0;
    const period = dash + 18;
    final mid = (top + bottom) / 2 + 8;
    final line = Paint()
      ..color = colors.textMuted.withValues(alpha: 0.6)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final shift = f.offset % period;
    for (var x = -shift; x < size.width; x += period) {
      canvas.drawLine(Offset(x, mid), Offset(x + dash, mid), line);
    }

    // Vệt gió sau xe – chỉ hiện khi đủ nhanh.
    if (f.intensity > 0.05) {
      final wind = Paint()
        ..color = colors.primary.withValues(alpha: math.min(0.5, f.intensity))
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      final tail = size.width * 0.32 - 40;
      for (final (i, dy) in const [-14.0, -4.0, 6.0].indexed) {
        final len = 14 + 22 * f.intensity + i * 4;
        final y = top + dy - 12;
        canvas.drawLine(Offset(tail - len, y), Offset(tail, y), wind);
      }
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.colors != colors;
}
