import 'package:fleet_companion/features/incident/shared/evidence_thumbnail.dart';
import 'package:fleet_companion/features/incident/shared/format_bytes.dart';
import 'package:fleet_companion/features/incident/shared/progress_bar.dart';
import 'package:fleet_companion/features/incident/shared/upload_state_chip.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:flutter/material.dart';

/// Một file bằng chứng (màn Ghi nhận sự cố): thumbnail 52 · tên + chip · dung lượng +
/// chi tiết · thanh tiến độ (khi đang kiểm / đang tải). Bấm → màn Chi tiết bằng chứng.
class AttachmentTile extends StatelessWidget {
  const AttachmentTile({
    required this.evidence,
    this.onTap,
    this.selected = false,
    super.key,
  });

  final Evidence evidence;
  final VoidCallback? onTap;

  /// Đang hiện ở pane chi tiết (màn rộng) → viền primary.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final e = evidence;
    final size = formatBytes(e.sizeBytes, locale);
    final detail = switch (e.state) {
      EvidenceState.hashing => '$size · ${lang.evidenceHashingDetail}',
      EvidenceState.hashed when e.draft =>
        '$size · ${lang.evidenceDraftDetail}',
      EvidenceState.hashed => '$size · ${lang.evidenceQueuedDetail}',
      EvidenceState.uploading =>
        '${formatBytes(e.uploadedBytes, locale)} / $size',
      EvidenceState.verified => size,
      EvidenceState.mismatch => lang.evidenceMismatchDetail,
      EvidenceState.missingFile => lang.evidenceMissingDetail,
    };
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
        side: BorderSide(color: selected ? colors.primary : colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              EvidenceThumbnail(evidence: e),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Row(
                      spacing: AppSpacing.sm,
                      children: [
                        Expanded(
                          child: Text(
                            e.fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium?.copyWith(fontSize: 14),
                          ),
                        ),
                        UploadStateChip(evidence: e),
                      ],
                    ),
                    Text(
                      detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: e.state.isError
                            ? colors.error
                            : colors.textMuted,
                      ),
                    ),
                    if (e.state == EvidenceState.hashing) ...[
                      const SizedBox(height: 3),
                      const ProgressBar(value: null, tone: Tone.neutral),
                    ] else if (e.state == EvidenceState.uploading) ...[
                      const SizedBox(height: 3),
                      ProgressBar(value: e.progress),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
