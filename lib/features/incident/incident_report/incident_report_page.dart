import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/incident/incident_report/bloc/incident_report_cubit.dart';
import 'package:fleet_companion/features/incident/incident_report/popup/evidence_detail_sheet.dart';
import 'package:fleet_companion/features/incident/incident_report/widgets/attachment_tile.dart';
import 'package:fleet_companion/features/incident/shared/incident_header.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/responsive/two_pane.dart';
import 'package:fleet_companion/shared/ui/widgets/app_text_field.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:fleet_companion/shared/ui/widgets/app_top_bar.dart';
import 'package:fleet_companion/shared/ui/widgets/section_title.dart';
import 'package:fleet_companion/shared/ui/widgets/top_bar_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Ghi nhận sự cố – toàn màn (ngoài khung tab). Chụp / quay / chọn → file
/// hiện ngay, nằm trên máy (nháp) tới khi bấm "Gửi sự cố"; sau đó tải ở nền
/// qua bộ đồng bộ, rời màn không dừng tải.
///
/// Màn rộng ([TwoPane.fits]): trái là màn như điện thoại, phải là chi tiết file
/// đang chọn (thay bottom sheet).
class IncidentReportPage extends StatefulWidget {
  const IncidentReportPage({super.key});

  @override
  State<IncidentReportPage> createState() => _IncidentReportPageState();
}

class _IncidentReportPageState extends State<IncidentReportPage> {
  /// File người dùng chọn ở màn rộng; `null` / đã xoá → file đầu danh sách.
  final _selected = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Scaffold(
      bottomNavigationBar: const _SubmitBar(),
      body: SafeArea(
        child: BlocBuilder<IncidentReportCubit, IncidentReportState>(
          buildWhen: (prev, next) =>
              prev.incidentId != next.incidentId ||
              prev.openFailure != next.openFailure,
          builder: (context, state) {
            if (state.openFailure case final failure?) {
              return _Message(text: failure.message(context));
            }
            if (state.incidentId == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return TwoPane.builder(
              primary: (_, {required split}) => _form(lang, split: split),
              secondary: (_) => _DetailPane(selected: _selected),
            );
          },
        ),
      ),
    );
  }

  Widget _form(AppLocalizations lang, {required bool split}) {
    return TopBarLayout(
      topBar: AppTopBar(title: lang.incidentTitle),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              0,
            ),
            sliver: SliverList.list(
              children: const [
                _Header(),
                SizedBox(height: AppSpacing.md),
                _SubmitStatus(),
                SizedBox(height: AppSpacing.lg),
                _NoteField(),
                SizedBox(height: AppSpacing.lg),
                _CaptureButtons(),
                SizedBox(height: AppSpacing.lg),
                _ListTitle(),
                SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
          _EvidenceList(selected: split ? _selected : null),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),
    );
  }
}

/// File hiện ở pane chi tiết: đã chọn nếu còn, không thì file đầu.
String? _shownId(List<Evidence> evidence, String? selected) {
  final ids = evidence.map((e) => e.id);
  return ids.contains(selected) ? selected : ids.firstOrNull;
}

/// Pane phải (màn rộng): chi tiết file đang chọn, cập nhật trực tiếp.
class _DetailPane extends StatelessWidget {
  const _DetailPane({required this.selected});

  final ValueNotifier<String?> selected;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      IncidentReportCubit,
      IncidentReportState,
      List<Evidence>
    >(
      selector: (s) => s.evidence,
      builder: (context, evidence) => ValueListenableBuilder(
        valueListenable: selected,
        builder: (context, selectedId, _) {
          final id = _shownId(evidence, selectedId);
          if (id == null) return _Message(text: context.lang.incidentEmpty);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: EvidenceDetailSheet(
              key: ValueKey(id),
              evidenceId: id,
              embedded: true,
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<IncidentReportCubit, IncidentReportState, Incident?>(
      selector: (s) => s.incident,
      builder: (context, incident) => incident == null
          ? const SizedBox(height: 72)
          : IncidentHeader(incident: incident),
    );
  }
}

/// Lưu khi mất focus (và khi rời màn – `IncidentReportCubit.close`).
class _NoteField extends StatelessWidget {
  const _NoteField();

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final cubit = context.read<IncidentReportCubit>();
    return BlocBuilder<IncidentReportCubit, IncidentReportState>(
      // Chỉ cần giá trị ban đầu (lúc sự cố vừa đọc xong); sau đó ô tự giữ chữ.
      buildWhen: (prev, next) =>
          (prev.incident == null) != (next.incident == null),
      builder: (context, state) => Focus(
        onFocusChange: (focused) {
          if (!focused) unawaited(cubit.saveNote());
        },
        child: AppTextField(
          key: ValueKey(state.incident == null),
          label: lang.incidentNoteLabel,
          hint: lang.incidentNoteHint,
          initialValue: state.incident?.note,
          onChanged: (v) => cubit.draftNote = v,
          textInputAction: TextInputAction.done,
        ),
      ),
    );
  }
}

class _CaptureButtons extends StatelessWidget {
  const _CaptureButtons();

  Future<void> _capture(BuildContext context, EvidenceKind kind) async {
    final result = await context.read<IncidentReportCubit>().capture(kind);
    if (!context.mounted) return;
    if (result case Err(:final failure)) {
      AppToast.show(context, title: failure.message(context), tone: Tone.error);
    }
  }

  Future<void> _pickFromLibrary(BuildContext context) async {
    final result = await context.read<IncidentReportCubit>().pickFromLibrary();
    if (!context.mounted) return;
    switch (result) {
      case Err(:final failure):
        AppToast.show(
          context,
          title: failure.message(context),
          tone: Tone.error,
        );
      case Ok(:final value):
        final lang = context.lang;
        final skipped = [
          if (value.overLimit > 0)
            lang.incidentFilesOverLimit(
              value.overLimit,
              EvidenceLimits.maxVideos,
              EvidenceLimits.maxPhotos,
            ),
          if (value.tooLarge > 0)
            lang.incidentFilesTooLarge(
              value.tooLarge,
              IncidentReportCubit.maxLibraryFileMb,
            ),
        ];
        if (skipped.isNotEmpty) {
          AppToast.show(context, title: skipped.join('\n'), tone: Tone.warning);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final color = colors.text;
    return BlocSelector<
      IncidentReportCubit,
      IncidentReportState,
      ({bool capturing, bool photo, bool video})
    >(
      selector: (s) => (
        capturing: s.capturing,
        photo: s.canAdd(EvidenceKind.photo),
        video: s.canAdd(EvidenceKind.video),
      ),
      builder: (context, s) {
        final capturing = s.capturing;
        Widget button(String icon, String label, EvidenceKind kind) => Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed:
                capturing || !(kind == EvidenceKind.photo ? s.photo : s.video)
                ? null
                : () => unawaited(_capture(context, kind)),
            icon: AppIcon(icon, size: 20, color: color),
            label: Text(label),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Row(
              spacing: AppSpacing.md,
              children: [
                button(
                  AppIcons.camera,
                  lang.incidentTakePhoto,
                  EvidenceKind.photo,
                ),
                button(
                  AppIcons.video,
                  lang.incidentRecordVideo,
                  EvidenceKind.video,
                ),
              ],
            ),
            // Hàng riêng: 3 nút một hàng quá chật trên điện thoại.
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: capturing || !(s.photo || s.video)
                  ? null
                  : () => unawaited(_pickFromLibrary(context)),
              // Đang thêm (chuyển file, đọc video) → vòng quay thay icon.
              icon: capturing
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : AppIcon(AppIcons.image, size: 20, color: color),
              label: Text(
                capturing ? lang.incidentAdding : lang.incidentPickFromLibrary,
              ),
            ),
            Text(
              lang.incidentLimitHint(
                EvidenceLimits.maxVideos,
                EvidenceLimits.maxPhotos,
              ),
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Sau khi gửi: tiến độ cả sự cố. Trước khi gửi: nhắc file chỉ nằm trên máy.
class _SubmitStatus extends StatelessWidget {
  const _SubmitStatus();

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    return BlocSelector<
      IncidentReportCubit,
      IncidentReportState,
      ({bool submitted, int done, int total})
    >(
      selector: (s) => (
        submitted: s.submitted,
        done: s.verifiedCount,
        total: s.evidence.length,
      ),
      builder: (context, s) {
        final done = s.submitted && s.done == s.total;
        final (text, icon, color) = switch (s) {
          (submitted: false, done: _, total: _) => (
            lang.incidentDraftHint,
            AppIcons.clock,
            colors.textMuted,
          ),
          _ when done => (
            lang.incidentStatusDone,
            AppIcons.shieldCheck,
            colors.success,
          ),
          _ => (
            lang.incidentStatusUploading(s.done, s.total),
            AppIcons.upload,
            colors.primary,
          ),
        };
        return Row(
          spacing: 6,
          children: [
            AppIcon(icon, size: 16, color: color),
            Expanded(
              child: Text(
                text,
                style: context.textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Nút "Gửi sự cố" ghim dưới đáy – chỉ khi còn là nháp.
class _SubmitBar extends StatelessWidget {
  const _SubmitBar();

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<IncidentReportCubit>();
    final result = await context.withLoading(cubit.submit);
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        AppToast.show(
          context,
          title: context.lang.incidentSubmitted,
          tone: Tone.success,
        );
      case Err(:final failure):
        AppToast.show(
          context,
          title: failure.message(context),
          tone: Tone.error,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      IncidentReportCubit,
      IncidentReportState,
      ({bool show, bool enabled})
    >(
      selector: (s) => (
        show: s.incident != null && !s.submitted,
        enabled: s.canSubmit && !s.capturing,
      ),
      builder: (context, s) {
        if (!s.show) return const SizedBox.shrink();
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: s.enabled ? () => unawaited(_submit(context)) : null,
              icon: AppIcon(
                AppIcons.upload,
                size: 20,
                color: context.appColors.onPrimary,
              ),
              label: Text(context.lang.incidentSubmit),
            ),
          ),
        );
      },
    );
  }
}

class _ListTitle extends StatelessWidget {
  const _ListTitle();

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    return BlocSelector<IncidentReportCubit, IncidentReportState, (int, int)>(
      selector: (s) => (s.evidence.length, s.verifiedCount),
      builder: (context, counts) => Row(
        children: [
          SectionTitle(lang.incidentEvidenceCount(counts.$1)),
          const Spacer(),
          if (counts.$1 > 0)
            Text(
              lang.incidentVerifiedCount(counts.$2, counts.$1),
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

class _EvidenceList extends StatelessWidget {
  const _EvidenceList({this.selected});

  /// Có = màn rộng: bấm file chỉ đổi pane chi tiết, file đang hiện có viền.
  final ValueNotifier<String?>? selected;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      IncidentReportCubit,
      IncidentReportState,
      List<Evidence>
    >(
      selector: (s) => s.evidence,
      builder: (context, evidence) {
        if (evidence.isEmpty) {
          return SliverToBoxAdapter(
            child: _Message(text: context.lang.incidentEmpty),
          );
        }
        final selected = this.selected;
        Widget list(String? shownId) => SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          sliver: SliverList.separated(
            itemCount: evidence.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) {
              final e = evidence[i];
              return AttachmentTile(
                key: ValueKey(e.id),
                evidence: e,
                selected: e.id == shownId,
                onTap: selected != null
                    ? () => selected.value = e.id
                    : () => unawaited(EvidenceDetailSheet.show(context, e.id)),
              );
            },
          ),
        );
        if (selected == null) return list(null);
        return ValueListenableBuilder(
          valueListenable: selected,
          builder: (context, selectedId, _) =>
              list(_shownId(evidence, selectedId)),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xxl),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.appColors.textMuted,
      ),
    ),
  );
}
