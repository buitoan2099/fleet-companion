import 'package:fleet_companion/features/connection/bloc/connection_cubit.dart';
import 'package:fleet_companion/features/connection/widgets/ble_section.dart';
import 'package:fleet_companion/features/connection/widgets/connection_chip.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/widgets/app_card.dart';
import 'package:fleet_companion/shared/ui/widgets/app_segmented.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:fleet_companion/shared/ui/widgets/app_top_bar.dart';
import 'package:fleet_companion/shared/ui/widgets/radio_card.dart';
import 'package:fleet_companion/shared/ui/widgets/section_title.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:fleet_companion/shared/ui/widgets/top_bar_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Màn Kết nối xe. [ConnectionCubit] được cấp ở router.
class ConnectionPage extends StatelessWidget {
  const ConnectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectionCubit, ConnectionScreenState>(
      // Chỉ phản ứng khi một lần kết nối vừa kết thúc (connecting → …):
      // mở màn lúc đã kết nối (để ngắt) không bị đẩy về Bảng ĐK.
      listenWhen: (prev, curr) =>
          prev.connection is VehicleConnecting &&
          curr.connection != prev.connection,
      listener: (context, state) {
        final connection = state.connection;
        if (connection is VehicleConnected) {
          context.go(RoutePaths.dashboard); // Kết nối thành công → về Bảng ĐK
        } else if (connection case VehicleDisconnected(:final failure?)) {
          AppToast.show(
            context,
            title: failure.message(context),
            tone: Tone.error,
          );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: BlocBuilder<ConnectionCubit, ConnectionScreenState>(
              builder: (context, state) => TopBarLayout(
                horizontalPadding: 0,
                topBar: AppTopBar(
                  title: context.lang.vehicleConnectTitle,
                  large: true,
                ),
                body: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.lg,
                          children: [
                            _SourceTabs(state: state),
                            if (state.source == VehicleSourceType.simulator)
                              _SimulatorCard(state: state)
                            else
                              BleSection(state: state),
                          ],
                        ),
                      ),
                    ),
                    _ActionButton(state: state),
                    const SizedBox(height: AppSpacing.xxxl),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SourceTabs extends StatelessWidget {
  const _SourceTabs({required this.state});

  final ConnectionScreenState state;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final cubit = context.read<ConnectionCubit>();
    final editable = state.connection is VehicleDisconnected;
    return AppSegmented(
      // Thứ tự khớp enum VehicleSourceType { simulator, ble }.
      items: [lang.vehicleSourceSimulator, lang.vehicleSourceBluetooth],
      selectedIndex: state.source.index,
      onChanged: editable
          ? (i) => cubit.selectSource(VehicleSourceType.values[i])
          : null,
    );
  }
}

class _SimulatorCard extends StatelessWidget {
  const _SimulatorCard({required this.state});

  final ConnectionScreenState state;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;
    final cubit = context.read<ConnectionCubit>();
    final editable = state.connection is VehicleDisconnected;

    RadioCard option(DrivingScenario s, String title, String hint) => RadioCard(
      title: title,
      subtitle: hint,
      selected: state.scenario == s,
      onTap: editable ? () => cubit.selectScenario(s) : null,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              const ToneAvatar(icon: AppIcons.obdDevice, tone: Tone.primary),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(lang.vehicleSourceSimulator, style: text.titleMedium),
                    Text(
                      lang.vehicleSimulatorDescription,
                      style: text.bodySmall?.copyWith(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              ConnectionChip(connection: state.connection),
            ],
          ),
          SectionTitle(lang.vehicleScenario),
          Column(
            spacing: AppSpacing.sm,
            children: [
              option(
                DrivingScenario.city,
                lang.vehicleScenarioCity,
                lang.vehicleScenarioCityHint,
              ),
              option(
                DrivingScenario.highway,
                lang.vehicleScenarioHighway,
                lang.vehicleScenarioHighwayHint,
              ),
              option(
                DrivingScenario.incident,
                lang.vehicleScenarioIncident,
                lang.vehicleScenarioIncidentHint,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.state});

  final ConnectionScreenState state;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final cubit = context.read<ConnectionCubit>();
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: switch (state.connection) {
        VehicleConnected() => FilledButton(
          // Nút "nguy hiểm": nền error, chữ trắng.
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: context.colorScheme.onError,
          ),
          onPressed: cubit.disconnect,
          child: Text(lang.vehicleDisconnect),
        ),
        VehicleConnecting() => FilledButton.icon(
          onPressed: null,
          icon: const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: Text(lang.vehicleConnecting),
        ),
        VehicleDisconnected() => FilledButton.icon(
          // BLE chưa chọn thiết bị → khoá.
          onPressed: state.canConnect ? cubit.connect : null,
          icon: AppIcon(
            AppIcons.bluetooth,
            size: 20,
            color: state.canConnect ? colors.onPrimary : colors.textMuted,
          ),
          label: Text(lang.vehicleConnect),
        ),
      },
    );
  }
}
