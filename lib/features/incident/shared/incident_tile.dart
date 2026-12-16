import 'dart:async';

import 'package:fleet_companion/features/incident/shared/incident_header.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:fleet_companion/shared/ui/widgets/list_item_card.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Một dòng sự cố trong danh sách (màn Cảnh báo – router lắp vào): avatar
/// theo loại · "loại · HH:mm" · "n bằng chứng" · chip trạng thái. Bấm →
/// màn Ghi nhận sự cố.
class IncidentTile extends StatelessWidget {
  const IncidentTile({required this.item, super.key});

  final IncidentOverview item;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final f = AppFormat.of(context);
    final incident = item.incident;
    final look = IncidentHeader.lookOf(lang, incident.type);
    final (label, tone) = switch (item) {
      _ when !incident.submitted => (lang.evidenceDraft, Tone.warning),
      IncidentOverview(errorCount: > 0) => (
        lang.incidentListErrors(item.errorCount),
        Tone.error,
      ),
      IncidentOverview(activeCount: > 0) => (
        lang.incidentListUploading,
        Tone.primary,
      ),
      _ => (lang.incidentListSent, Tone.success),
    };
    return ListItemCard(
      leading: ToneAvatar(icon: look.icon, tone: look.tone),
      title: '${look.label} · ${f.time(incident.occurredAt)}',
      subtitle: lang.incidentListFiles(item.fileCount),
      trailing: StatusChip(label: label, tone: tone, dense: true),
      onTap: () => unawaited(context.push(RoutePaths.incident(incident.id))),
    );
  }
}
