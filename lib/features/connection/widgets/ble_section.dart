import 'dart:async';

import 'package:fleet_companion/features/connection/bloc/connection_cubit.dart';
import 'package:fleet_companion/features/connection/widgets/ble_device_tile.dart';
import 'package:fleet_companion/features/connection/widgets/connection_chip.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/widgets/app_card.dart';
import 'package:fleet_companion/shared/ui/widgets/empty_state.dart';
import 'package:fleet_companion/shared/ui/widgets/section_title.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tab Bluetooth của màn Kết nối xe: trạng thái Bluetooth + danh sách quét.
///
/// Stateful để: kiểm lại Bluetooth khi quay về từ Cài đặt (`onResume`) và
/// giữ trạng thái mở / thu gọn nhóm "Thiết bị khác" (chỉ là UI).
class BleSection extends StatefulWidget {
  const BleSection({required this.state, super.key});

  final ConnectionScreenState state;

  @override
  State<BleSection> createState() => _BleSectionState();
}

class _BleSectionState extends State<BleSection> {
  late final AppLifecycleListener _lifecycle;
  bool _showOthers = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ConnectionCubit>();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(cubit.checkBluetooth()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;
    final state = widget.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        AppCard(
          child: Row(
            spacing: AppSpacing.md,
            children: [
              const ToneAvatar(icon: AppIcons.bluetooth, tone: Tone.primary),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(lang.vehicleSourceBluetooth, style: text.titleMedium),
                    Text(
                      lang.vehicleBleDescription,
                      style: text.bodySmall?.copyWith(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              ConnectionChip(connection: state.connection),
            ],
          ),
        ),
        _body(context, state),
      ],
    );
  }

  Widget _body(BuildContext context, ConnectionScreenState state) {
    final lang = context.lang;
    final cubit = context.read<ConnectionCubit>();
    final settings = OutlinedButton(
      onPressed: cubit.openSettings,
      child: Text(lang.vehicleOpenSettings),
    );
    return switch (state.bluetooth) {
      null => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: CircularProgressIndicator(),
        ),
      ),
      BluetoothStatus.unsupported => EmptyState(
        illustration: AppIllustrations.vehicleConnect,
        title: lang.vehicleBluetoothUnsupported,
      ),
      BluetoothStatus.off => EmptyState(
        illustration: AppIllustrations.vehicleConnect,
        title: lang.vehicleBluetoothOff,
        description: lang.vehicleBluetoothOffHint,
        action: settings,
      ),
      BluetoothStatus.unauthorized => EmptyState(
        illustration: AppIllustrations.vehicleConnect,
        title: lang.vehicleBluetoothUnauthorized,
        description: lang.vehicleBluetoothUnauthorizedHint,
        action: Column(
          spacing: AppSpacing.sm,
          children: [
            FilledButton(
              onPressed: cubit.allowBluetooth,
              child: Text(lang.vehicleAllowBluetooth),
            ),
            TextButton(
              onPressed: cubit.openSettings,
              child: Text(lang.vehicleOpenSettings),
            ),
          ],
        ),
      ),
      BluetoothStatus.on => _devices(context, state),
    };
  }

  Widget _devices(BuildContext context, ConnectionScreenState state) {
    final lang = context.lang;
    final cubit = context.read<ConnectionCubit>();
    final editable = state.connection is VehicleDisconnected;
    final last = state.lastDevice;

    BleDeviceTile tile(BleDevice d) => BleDeviceTile(
      name: d.name,
      rssi: d.rssi,
      obd: d.likelyObd,
      selected: d.id == state.selectedDeviceId,
      onTap: editable ? () => cubit.selectDevice(d.id) : null,
    );

    // Mạnh nhất lên đầu: thường là bộ đọc cắm trong xe đang ngồi.
    final seen = [...state.devices]..sort((a, b) => b.rssi.compareTo(a.rssi));
    final lastSeen = seen.where((d) => d.id == last?.id).firstOrNull;
    final obd = seen.where((d) => d.likelyObd && d.id != last?.id).toList();
    // Thiết bị không tên gần như chắc không phải bộ đọc OBD → ẩn cho gọn.
    final others = seen
        .where((d) => !d.likelyObd && d.name != null && d.id != last?.id)
        .toList();

    final nothing = last == null && obd.isEmpty && others.isEmpty;
    final scanAgain = TextButton(
      onPressed: state.scanning || !editable ? null : cubit.scan,
      child: Text(lang.vehicleScanAgain),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(lang.vehicleNearbyDevices),
            // Giữ chỗ cao 2 khi không quét → danh sách không nhảy.
            SizedBox(
              height: 2,
              child: state.scanning ? const LinearProgressIndicator() : null,
            ),
          ],
        ),
        // Đang quét mà chưa thấy gì: thanh 2 px quá kín đáo → thêm vòng xoay + chữ.
        if (nothing && state.scanning)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Column(
              spacing: AppSpacing.md,
              children: [
                const CircularProgressIndicator(),
                Text(
                  lang.vehicleScanning,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.appColors.textMuted,
                  ),
                ),
              ],
            ),
          )
        else if (nothing)
          EmptyState(
            illustration: AppIllustrations.vehicleConnect,
            title: lang.vehicleNoDevices,
            description: lang.vehicleNoDevicesHint,
            action: OutlinedButton(
              onPressed: editable ? cubit.scan : null,
              child: Text(lang.vehicleScanAgain),
            ),
          )
        else ...[
          if (last != null) ...[
            Text(lang.vehicleDevicesUsed, style: context.textTheme.labelLarge),
            BleDeviceTile(
              name: lastSeen?.name ?? last.name,
              rssi: lastSeen?.rssi,
              obd: true,
              selected: last.id == state.selectedDeviceId,
              onTap: editable ? () => cubit.selectDevice(last.id) : null,
            ),
          ],
          if (obd.isNotEmpty) ...[
            Text(lang.vehicleDevicesObd, style: context.textTheme.labelLarge),
            ...obd.map(tile),
          ],
          if (others.isNotEmpty) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _showOthers = !_showOthers),
                // Chưa có icon mũi tên xuống → xoay chevron phải.
                icon: RotatedBox(
                  quarterTurns: _showOthers ? 3 : 1,
                  child: const AppIcon(AppIcons.chevronRight, size: 18),
                ),
                label: Text(lang.vehicleDevicesOther(others.length)),
              ),
            ),
            if (_showOthers) ...others.map(tile),
          ],
          if (!state.scanning) Center(child: scanAgain),
        ],
      ],
    );
  }
}
