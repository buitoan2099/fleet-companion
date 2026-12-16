import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/incident/incident_report/bloc/incident_report_cubit.dart';
import 'package:fleet_companion/features/incident/shared/evidence_thumbnail.dart';
import 'package:fleet_companion/features/incident/shared/format_bytes.dart';
import 'package:fleet_companion/features/incident/shared/progress_bar.dart';
import 'package:fleet_companion/features/incident/shared/upload_state_chip.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/widgets/app_bottom_sheet.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Chi tiết bằng chứng: bottom sheet (điện thoại) hoặc pane phải của màn Ghi
/// nhận sự cố trên màn rộng ([embedded]). Nghe Cubit của màn để tiến độ chạy
/// trực tiếp; file bị xoá → sheet tự đóng (pane thì màn tự chọn file khác).
///
/// Chưa có (so với spec): tốc độ / thời gian còn lại, số lần thử lại, dòng sự
/// kiện gần nhất, Tạm dừng / Tiếp tục.
class EvidenceDetailSheet extends StatelessWidget {
  const EvidenceDetailSheet({
    required this.evidenceId,
    this.embedded = false,
    super.key,
  });

  final String evidenceId;

  /// Nằm trong pane (không phải sheet): không tự `pop` khi file mất.
  final bool embedded;

  static Future<void> show(BuildContext context, String evidenceId) {
    final cubit = context.read<IncidentReportCubit>();
    return AppBottomSheet.show<void>(
      context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: EvidenceDetailSheet(evidenceId: evidenceId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<IncidentReportCubit, IncidentReportState>(
      listenWhen: (_, next) => !embedded && _find(next) == null,
      listener: (context, _) => Navigator.of(context).pop(),
      builder: (context, state) {
        final e = _find(state);
        if (e == null) return const SizedBox.shrink();
        return _Body(evidence: e);
      },
    );
  }

  Evidence? _find(IncidentReportState s) =>
      s.evidence.where((e) => e.id == evidenceId).firstOrNull;
}

class _Body extends StatelessWidget {
  const _Body({required this.evidence});

  final Evidence evidence;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final e = evidence;
    final size = formatBytes(e.sizeBytes, locale);
    final takenAt = DateFormat.Hm(locale).format(e.createdAt.toLocal());
    final inProgress =
        !e.draft &&
        (e.state == EvidenceState.uploading || e.state == EvidenceState.hashed);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          spacing: AppSpacing.md,
          children: [
            EvidenceThumbnail(evidence: e, size: 64),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    e.fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleLarge?.copyWith(fontSize: 18),
                  ),
                  Text(
                    '$size · $takenAt',
                    style: text.bodySmall?.copyWith(color: colors.textMuted),
                  ),
                ],
              ),
            ),
            UploadStateChip(evidence: e),
          ],
        ),
        if (e.state.isError)
          Text(
            e.state == EvidenceState.mismatch
                ? lang.evidenceMismatchDetail
                : lang.evidenceMissingDetail,
            style: text.bodyMedium?.copyWith(color: colors.error),
          ),
        if (inProgress) ...[
          Row(
            children: [
              Text('${(e.progress * 100).floor()}%', style: text.titleMedium),
              const Spacer(),
              Text(
                '${lang.evidenceUploaded} '
                '${formatBytes(e.uploadedBytes, locale)} / $size',
                style: text.bodySmall?.copyWith(color: colors.textMuted),
              ),
            ],
          ),
          ProgressBar(value: e.progress),
        ],
        _Actions(evidence: e),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.evidence});

  final Evidence evidence;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final delete = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(foregroundColor: colors.error),
      onPressed: () => unawaited(_confirmDelete(context)),
      icon: AppIcon(AppIcons.trash, size: 20, color: colors.error),
      label: Text(lang.evidenceDelete),
    );
    if (evidence.state != EvidenceState.mismatch) return delete;
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(child: delete),
        Expanded(
          child: FilledButton.icon(
            onPressed: () async {
              final result = await context.read<IncidentReportCubit>().restart(
                evidence.id,
              );
              if (!context.mounted) return;
              _toastError(context, result);
            },
            icon: AppIcon(AppIcons.sync, size: 20, color: colors.onPrimary),
            label: Text(lang.evidenceRestart),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final lang = context.lang;
    final colors = context.appColors;
    final cubit = context.read<IncidentReportCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.evidenceDeleteConfirmTitle),
        content: Text(
          evidence.draft
              ? lang.evidenceDeleteConfirmDraft
              : lang.evidenceDeleteConfirmSubmitted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(lang.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: colors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(lang.evidenceDelete),
          ),
        ],
      ),
    );
    if (!(ok ?? false)) return;
    // Xoá xong → danh sách không còn file → sheet tự đóng (listener ở trên).
    final result = await cubit.delete(evidence.id);
    if (!context.mounted) return;
    _toastError(context, result);
  }

  static void _toastError(BuildContext context, Result<Unit> result) {
    if (result case Err(:final failure)) {
      AppToast.show(context, title: failure.message(context), tone: Tone.error);
    }
  }
}
