import 'dart:async';

import 'package:fleet_companion/features/settings/bloc/settings_cubit.dart';
import 'package:fleet_companion/features/settings/bloc/sync_status_cubit.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Nút Đăng xuất riêng ở cuối màn Cài đặt: viền + chữ màu `error`, cao 56.
/// Bấm → hộp xác nhận → `SettingsCubit.logout` (router tự về màn đăng nhập).
/// Còn mục chưa gửi (`SyncStatusCubit`) → hộp xác nhận nói rõ số mục: dữ liệu
/// giữ trên máy, gửi tiếp khi tài khoản này đăng nhập lại.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      height: 56,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.error,
          side: BorderSide(color: colors.error),
        ),
        onPressed: () => unawaited(_confirm(context)),
        icon: AppIcon(AppIcons.logout, size: 20, color: colors.error),
        label: Text(context.lang.authSignOut),
      ),
    );
  }

  static Future<void> _confirm(BuildContext context) async {
    final lang = context.lang;
    final colors = context.appColors;
    final cubit = context.read<SettingsCubit>();
    final pending = context.read<SyncStatusCubit>().state.pending;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.authSignOutConfirm),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            Text(lang.authSignOutBody),
            if (pending > 0)
              Text(
                lang.authSignOutPending(pending),
                style: TextStyle(color: colors.warning),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(lang.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: colors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(lang.authSignOut),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.logout();
  }
}
