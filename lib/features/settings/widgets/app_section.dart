import 'dart:async';

import 'package:fleet_companion/features/settings/bloc/settings_cubit.dart';
import 'package:fleet_companion/features/settings/popup/choice_sheet.dart';
import 'package:fleet_companion/features/settings/widgets/settings_group.dart';
import 'package:fleet_companion/features/settings/widgets/settings_row.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/preferences/bloc/app_cubit.dart';
import 'package:fleet_companion/shared/preferences/bloc/app_state.dart';
import 'package:fleet_companion/shared/ui/widgets/app_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Cài đặt › Ứng dụng: nguồn dữ liệu xe, ngôn ngữ, giao diện,
/// phiên bản.
/// Theme / ngôn ngữ nằm ở [AppCubit] (cấp ở gốc app – `MaterialApp` cần).
class AppSection extends StatelessWidget {
  const AppSection({required this.version, super.key});

  /// Vd "1.0.0 (dev)".
  final String version;

  /// Tên ngôn ngữ viết bằng chính ngôn ngữ đó (quy ước chung) → không dịch.
  static const _nativeNames = {'vi': 'Tiếng Việt', 'en': 'English'};

  /// Mốc cố định cho dòng "ví dụ định dạng" (không đổi theo ngày).
  static final _sample = DateTime(2026, 12, 1, 17, 45);

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return BlocBuilder<AppCubit, AppState>(
      builder: (context, state) => SettingsGroup(
        title: lang.settingsApp,
        rows: [
          SettingsRow(
            label: lang.settingsVehicleSource,
            value: switch (context.select<SettingsCubit, VehicleSourceType?>(
              (c) => c.state.vehicleSource,
            )) {
              VehicleSourceType.simulator => lang.vehicleSourceSimulator,
              VehicleSourceType.ble => lang.vehicleSourceBluetooth,
              null => lang.settingsVehicleSourceNone,
            },
            onTap: () => unawaited(context.push<void>(RoutePaths.connection)),
          ),
          SettingsRow(
            label: lang.language,
            value: state.locale == null
                ? lang.languageSystem
                : _nativeNames[state.locale!.languageCode],
            onTap: () => unawaited(_pickLanguage(context, state.locale)),
          ),
          SettingsRow(
            label: lang.appearance,
            value: _themeName(context, state.themeMode),
            onTap: () => unawaited(_pickTheme(context, state.themeMode)),
          ),
          // Chỉ hiển thị, không bấm được.
          SettingsRow(label: lang.settingsVersion, value: version),
        ],
      ),
    );
  }

  static String _themeName(BuildContext context, ThemeMode mode) {
    final lang = context.lang;
    return switch (mode) {
      ThemeMode.system => lang.themeSystem,
      ThemeMode.light => lang.themeLight,
      ThemeMode.dark => lang.themeDark,
    };
  }

  /// Ví dụ định dạng thật của [code]: "12,4 km · 1/12/2026 · 17:45".
  static String _formatSample(String code) {
    final distance = NumberFormat('#,##0.0', code).format(12.4);
    final date = DateFormat.yMd(code).format(_sample);
    final time = DateFormat.jm(code).format(_sample);
    return '$distance km · $date · $time';
  }

  static Future<void> _pickLanguage(BuildContext context, Locale? current) {
    final lang = context.lang;
    final cubit = context.read<AppCubit>();
    final system = View.of(context).platformDispatcher.locale.languageCode;
    // Máy để ngôn ngữ app không hỗ trợ → app dùng tiếng Anh.
    final systemName = _nativeNames[system] ?? _nativeNames['en']!;
    return AppBottomSheet.show<void>(
      context,
      builder: (_) => ChoiceSheet<String?>(
        title: lang.language,
        hint: lang.languageSheetHint,
        selected: current?.languageCode,
        options: [
          (
            value: null,
            title: lang.languageSystem,
            subtitle: lang.languageCurrent(systemName),
          ),
          for (final MapEntry(key: code, value: name) in _nativeNames.entries)
            (value: code, title: name, subtitle: _formatSample(code)),
        ],
        onApply: (code) =>
            unawaited(cubit.setLocale(code == null ? null : Locale(code))),
      ),
    );
  }

  static Future<void> _pickTheme(BuildContext context, ThemeMode current) {
    final cubit = context.read<AppCubit>();
    return AppBottomSheet.show<void>(
      context,
      builder: (context) => ChoiceSheet<ThemeMode>(
        title: context.lang.appearance,
        selected: current,
        options: [
          for (final mode in ThemeMode.values)
            (value: mode, title: _themeName(context, mode), subtitle: null),
        ],
        onApply: (mode) => unawaited(cubit.setThemeMode(mode)),
      ),
    );
  }
}
