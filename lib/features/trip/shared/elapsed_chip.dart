import 'dart:async';

import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:flutter/material.dart';

/// Chip "ĐANG GHI · HH:mm:ss" – tự đếm mỗi giây, chỉ widget này rebuild.
class ElapsedChip extends StatefulWidget {
  const ElapsedChip({required this.startedAt, this.clock, super.key});

  /// Mốc đếm: giờ bắt đầu cộng thời gian dừng (`TripStatus.elapsedFrom`).
  final DateTime startedAt;

  /// Mặc định `DateTime.now`; test truyền đồng hồ cố định.
  final DateTime Function()? clock;

  @override
  State<ElapsedChip> createState() => _ElapsedChipState();
}

class _ElapsedChipState extends State<ElapsedChip> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = (widget.clock ?? DateTime.now)();
    return StatusChip(
      label: context.lang.tripRecording(
        formatElapsed(now.difference(widget.startedAt)),
      ),
      tone: Tone.error,
      showDot: true,
      pulse: true,
    );
  }
}

/// `HH:mm:ss`; âm (lệch đồng hồ) → 00:00:00.
String formatElapsed(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(s ~/ 3600)}:${two(s ~/ 60 % 60)}:${two(s % 60)}';
}
