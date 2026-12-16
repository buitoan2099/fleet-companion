import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/widgets/list_item_card.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Thẻ thông tin sự cố đầu màn Ghi nhận sự cố: loại · giờ · toạ độ.
class IncidentHeader extends StatelessWidget {
  const IncidentHeader({required this.incident, super.key});

  final Incident incident;

  static ({String label, String icon, Tone tone}) lookOf(
    AppLocalizations lang,
    IncidentType type,
  ) => switch (type) {
    IncidentType.dtc => (
      label: lang.incidentTypeDtc,
      icon: AppIcons.obdDevice,
      tone: Tone.primary,
    ),
    IncidentType.lowFuel => (
      label: lang.alertLowFuel,
      icon: AppIcons.fuel,
      tone: Tone.neutral,
    ),
    IncidentType.other => (
      label: lang.incidentTypeOther,
      icon: AppIcons.alertTriangle,
      tone: Tone.neutral,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final look = lookOf(lang, incident.type);
    final time = DateFormat.Hm(locale).format(incident.occurredAt.toLocal());
    final lat = incident.lat;
    final lng = incident.lng;
    final where = lat != null && lng != null
        ? '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}'
        : lang.incidentNoLocation;
    return ListItemCard(
      leading: ToneAvatar(icon: look.icon, tone: look.tone),
      title: look.label,
      subtitle: '$time · $where',
    );
  }
}
