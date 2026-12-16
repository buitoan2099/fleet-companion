import 'dart:async';

import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/features/trip/shared/interrupt_reason_text.dart';
import 'package:fleet_companion/features/trip/shared/trip_actions.dart';
import 'package:fleet_companion/features/trip/shared/trip_live_view.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';

/// Màn chuyến đi đang ghi – toàn màn (ngoài khung tab): bản đồ + tấm chỉ số.
///
/// Chuyến kết thúc ở nơi khác (nút Dừng trên thông báo Android) → tự đóng màn.
class TripRecordingPage extends StatefulWidget {
  const TripRecordingPage({this.tileProvider, super.key});

  /// Chỉ test truyền (không tải ảnh nền qua mạng).
  final TileProvider? tileProvider;

  @override
  State<TripRecordingPage> createState() => _TripRecordingPageState();
}

class _TripRecordingPageState extends State<TripRecordingPage> {
  Future<void> _showInterrupted(TripInterrupted status) async {
    final lang = context.lang;
    final resume = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.tripInterruptedTitle),
        content: Text(
          '${interruptReasonText(lang, status.reason)}\n\n'
          '${lang.tripInterruptedChoice}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(lang.commonClose),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(lang.tripResume),
          ),
        ],
      ),
    );
    // "Đóng" → vẫn ở màn, tấm đáy có "Kết thúc" / "Ghi tiếp".
    if ((resume ?? false) && mounted) await TripActions.resume(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TripCubit, TripScreenState>(
      listenWhen: (prev, next) => prev.status != next.status,
      listener: (context, state) {
        switch (state.status) {
          case null:
            if (context.canPop()) context.pop();
          case final TripInterrupted interrupted:
            unawaited(_showInterrupted(interrupted));
          case TripRecording():
            break;
        }
      },
      child: Scaffold(body: TripLiveView(tileProvider: widget.tileProvider)),
    );
  }
}
