import 'package:fleet_companion/features/alerts/shared/alert_presentation.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:fleet_companion/shared/ui/widgets/list_item_card.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:flutter/material.dart';

/// Một cảnh báo trong danh sách. Đã đọc → mờ 0.6.
class AlertTile extends StatelessWidget {
  const AlertTile({required this.alert, required this.onTap, super.key});

  final Alert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = AppFormat.of(context);
    return ListItemCard(
      onTap: onTap,
      dimmed: alert.read,
      crossAxisAlignment: CrossAxisAlignment.start,
      leading: ToneAvatar(icon: alert.icon, tone: alert.tone),
      title: alert.title(f.lang),
      subtitle: alert.description(f.lang),
      subtitleMaxLines: 2,
      trailing: Text(
        f.time(alert.occurredAt),
        style: context.textTheme.bodySmall?.copyWith(
          color: context.appColors.textMuted,
        ),
      ),
    );
  }
}
