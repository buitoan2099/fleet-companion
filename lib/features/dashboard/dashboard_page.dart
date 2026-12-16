import 'package:fleet_companion/features/dashboard/bloc/dashboard_cubit.dart';
import 'package:fleet_companion/features/dashboard/widgets/dashboard_header.dart';
import 'package:fleet_companion/features/dashboard/widgets/disconnected_view.dart';
import 'package:fleet_companion/features/dashboard/widgets/live_view.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:fleet_companion/shared/ui/widgets/top_bar_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bảng điều khiển. [DashboardCubit] được cấp ở router (lớp app), để feature
/// không phải import DI.
///
/// Không có AppBar: đầu màn là lời chào + tên xe ([DashboardHeader], ghim cố
/// định), dưới là chip trạng thái (cuộn). Chip GPS, nút đồng bộ, nút "Bắt đầu chuyến đi" chưa hiện
/// – chờ tính năng tương ứng.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.screenH,
    AppSpacing.lg,
    AppSpacing.screenH,
    AppSpacing.xxl,
  );

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final name = context.read<DashboardCubit>().driverName;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<DashboardCubit, DashboardState>(
          buildWhen: (prev, next) {
            switch ((prev, next)) {
              case (final DashboardConnected p, final DashboardConnected n):
                return p.info != n.info || p.source != n.source;
              default:
                return prev.runtimeType != next.runtimeType;
            }
          },
          builder: (context, state) => switch (state) {
            DashboardDisconnected() => TopBarLayout(
              topPadding: AppSpacing.lg,
              topBar: DashboardHeader(title: lang.navDashboard, name: name),
              body: const DisconnectedView(),
            ),
            DashboardConnecting() => TopBarLayout(
              topPadding: AppSpacing.lg,
              topBar: DashboardHeader(title: lang.navDashboard, name: name),
              body: const Center(child: CircularProgressIndicator()),
            ),
            DashboardConnected(
              :final source,
              :final info,
              :final readFailure,
            ) =>
              TopBarLayout(
                topPadding: AppSpacing.lg,
                topBar: DashboardHeader(title: _vehicleTitle(info), name: name),
                body: ListView(
                  padding: _padding,
                  children: [
                    _Chips(
                      children: [
                        StatusChip(
                          label: lang.vehicleConnectedVia(
                            _sourceLabel(context, source),
                          ),
                          tone: Tone.success,
                          showDot: true,
                          pulse: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    LiveView(readFailure: readFailure),
                  ],
                ),
              ),
            DashboardLost(:final info) => TopBarLayout(
              topPadding: AppSpacing.lg,
              topBar: DashboardHeader(title: _vehicleTitle(info), name: name),
              body: ListView(
                padding: _padding,
                children: [
                  _Chips(
                    children: [
                      StatusChip(
                        label: lang.vehicleDisconnected,
                        tone: Tone.error,
                        showDot: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const LiveView(lost: true),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }

  static String _vehicleTitle(VehicleInfo info) =>
      '${info.model} · ${info.plate}';

  static String _sourceLabel(BuildContext context, VehicleSourceType source) =>
      switch (source) {
        VehicleSourceType.simulator => context.lang.vehicleSourceSimulator,
        VehicleSourceType.ble => context.lang.vehicleSourceBluetooth,
      };
}

/// Hàng chip trạng thái: tự xuống dòng khi hẹp / chữ to (không cắt "…").
class _Chips extends StatelessWidget {
  const _Chips({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: children,
  );
}
