import 'dart:async';

import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/features/trip/shared/trip_idle_view.dart';
import 'package:fleet_companion/features/trip/trip/widgets/active_trip_view.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Tab Chuyến đi: chưa ghi → EmptyState + "Bắt đầu"; đang có chuyến →
/// [ActiveTripView] (cảnh xe chạy + chỉ số) + nút mở màn đang ghi (toàn màn,
/// ẩn thanh điều hướng – tránh chạm nhầm khi lái).
class TripPage extends StatelessWidget {
  const TripPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocSelector<TripCubit, TripScreenState, bool>(
          selector: (s) => s.status != null,
          builder: (context, active) => active
              ? ActiveTripView(
                  onOpen: () =>
                      unawaited(context.push(RoutePaths.tripRecording)),
                )
              : const TripIdleView(),
        ),
      ),
    );
  }
}
