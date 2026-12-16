import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:flutter/widgets.dart';

/// Nhãn / tông / icon của một trạng thái file – dùng chung cho chip, tile, sheet.
typedef EvidenceStateLook = ({String label, Tone tone, String icon});

/// File nháp (sự cố chưa gửi) đã kiểm xong → "Chưa gửi" thay vì "Chờ tải":
/// không có gì đang chờ mạng.
EvidenceStateLook evidenceStateLook(AppLocalizations lang, Evidence e) =>
    switch (e.state) {
      EvidenceState.hashed when e.draft => (
        label: lang.evidenceDraft,
        tone: Tone.neutral,
        icon: AppIcons.clock,
      ),
      EvidenceState.hashing => (
        label: lang.evidenceHashing,
        tone: Tone.neutral,
        icon: AppIcons.sync,
      ),
      EvidenceState.hashed => (
        label: lang.evidenceQueued,
        tone: Tone.warning,
        icon: AppIcons.cloudOff,
      ),
      EvidenceState.uploading => (
        label: '${(e.progress * 100).floor()}%',
        tone: Tone.primary,
        icon: AppIcons.upload,
      ),
      EvidenceState.verified => (
        label: lang.evidenceVerified,
        tone: Tone.success,
        icon: AppIcons.shieldCheck,
      ),
      EvidenceState.mismatch => (
        label: lang.evidenceMismatch,
        tone: Tone.error,
        icon: AppIcons.alertTriangle,
      ),
      EvidenceState.missingFile => (
        label: lang.evidenceMissing,
        tone: Tone.error,
        icon: AppIcons.alertTriangle,
      ),
    };

/// `StatusChip` bản nhỏ theo trạng thái file.
///
/// Chưa có "Chờ mạng" / "Thử lại" (suy từ `SyncStatus`, `sync_jobs`) – file
/// đang chờ hiện "Chờ tải".
class UploadStateChip extends StatelessWidget {
  const UploadStateChip({required this.evidence, super.key});

  final Evidence evidence;

  @override
  Widget build(BuildContext context) {
    final look = evidenceStateLook(context.lang, evidence);
    return StatusChip(
      label: look.label,
      tone: look.tone,
      icon: look.icon,
      dense: true,
    );
  }
}
