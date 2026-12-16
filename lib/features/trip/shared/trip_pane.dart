import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/features/trip/shared/trip_idle_view.dart';
import 'package:fleet_companion/features/trip/shared/trip_live_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';

/// Pane phải của Bảng điều khiển trên màn rộng: đang có chuyến → bản đồ +
/// chỉ số + nút (như màn đang ghi, không cần mở màn riêng); chưa có → mời bắt
/// đầu. Cần [TripCubit] phía trên.
class TripPane extends StatelessWidget {
  const TripPane({this.tileProvider, super.key});

  /// Chỉ test truyền (không tải ảnh nền qua mạng).
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: BlocSelector<TripCubit, TripScreenState, bool>(
        selector: (s) => s.status != null,
        builder: (context, active) => active
            ? TripLiveView(tileProvider: tileProvider)
            : const SafeArea(child: TripIdleView(openRecordingOnStart: false)),
      ),
    );
  }
}
