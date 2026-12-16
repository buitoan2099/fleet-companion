import 'package:fleet_companion/features/login/models/pending_account.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:flutter/material.dart';

/// Lựa chọn trên [PendingAccountsDialog].
enum PendingAccountsChoice { signIn, discard }

/// Hộp thoại ở màn đăng nhập: máy còn dữ liệu chưa gửi của tài khoản khác →
/// đăng nhập tài khoản đó để gửi tiếp, hoặc huỷ tải lên (xoá, hỏi lại lần
/// hai bằng [confirmDiscard]). Không đóng bằng chạm ra ngoài: phải chọn.
class PendingAccountsDialog extends StatelessWidget {
  const PendingAccountsDialog({required this.accounts, super.key});

  final List<PendingAccount> accounts;

  static Future<PendingAccountsChoice?> show(
    BuildContext context,
    List<PendingAccount> accounts,
  ) => showDialog<PendingAccountsChoice>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PendingAccountsDialog(accounts: accounts),
  );

  /// Xác nhận lần hai trước khi xoá; `true` = xoá.
  static Future<bool> confirmDiscard(BuildContext context) async {
    final lang = context.lang;
    final colors = context.appColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.pendingAccountsDiscardTitle),
        content: Text(lang.pendingAccountsDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(lang.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: colors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(lang.pendingAccountsDiscardConfirm),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;
    return AlertDialog(
      title: Text(lang.pendingAccountsTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            Text(lang.pendingAccountsBody),
            for (final a in accounts)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(switch (a.user) {
                    final u? => '${u.name} · ${u.phone}',
                    null => lang.pendingAccountsUnknown,
                  }, style: text.titleSmall),
                  Text(
                    lang.pendingAccountsCounts(
                      a.pending.trips,
                      a.pending.incidents,
                    ),
                    style: text.bodySmall?.copyWith(color: colors.textMuted),
                  ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: colors.error),
          onPressed: () =>
              Navigator.of(context).pop(PendingAccountsChoice.discard),
          child: Text(lang.pendingAccountsDiscard),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(PendingAccountsChoice.signIn),
          child: Text(lang.pendingAccountsSignIn),
        ),
      ],
    );
  }
}
