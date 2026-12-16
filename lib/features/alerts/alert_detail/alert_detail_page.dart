import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/alerts/alert_detail/bloc/alert_detail_cubit.dart';
import 'package:fleet_companion/features/alerts/alert_detail/widgets/alert_map.dart';
import 'package:fleet_companion/features/alerts/shared/alert_presentation.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/widgets/app_card.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:fleet_companion/shared/ui/widgets/app_top_bar.dart';
import 'package:fleet_companion/shared/ui/widgets/detail_stat.dart';
import 'package:fleet_companion/shared/ui/widgets/list_item_card.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:fleet_companion/shared/ui/widgets/top_bar_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';

/// Chi tiết cảnh báo (ngoài khung tab). [AlertDetailCubit] cấp ở
/// router (đã gọi `open(id)` – mở màn cũng đánh dấu đã đọc).
class AlertDetailPage extends StatelessWidget {
  const AlertDetailPage({this.tileProvider, super.key});

  /// Chỉ test truyền (bản đồ không tải ảnh nền qua mạng).
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AlertDetailCubit, AlertDetailState>(
          builder: (context, state) {
            final alert = state.alert;
            if (alert == null) {
              return TopBarLayout(
                topBar: AppTopBar(title: context.lang.alertDetailTitle),
                body: state.loaded
                    ? const _NotFound()
                    : const Center(child: CircularProgressIndicator()),
              );
            }
            return _Content(
              alert: alert,
              state: state,
              tileProvider: tileProvider,
            );
          },
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.alert, required this.state, this.tileProvider});

  final Alert alert;
  final AlertDetailState state;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    final f = AppFormat.of(context);
    final lang = f.lang;
    final tripId = alert.tripId;
    return TopBarLayout(
      topBar: AppTopBar(title: context.lang.alertDetailTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.lg,
          AppSpacing.screenH,
          AppSpacing.xxxl,
        ),
        children: [
          _Header(alert: alert),
          const SizedBox(height: AppSpacing.lg),
          if (tripId != null) ...[
            _MapCard(state: state, tileProvider: tileProvider),
            const SizedBox(height: AppSpacing.lg),
          ],
          Row(
            spacing: AppSpacing.sm,
            children: [
              for (final (label, value, unit) in _stats(f))
                Expanded(
                  child: DetailStat(label: label, value: value, unit: unit),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              children: [
                _InfoRow(
                  label: lang.alertLocation,
                  value: switch (state.at) {
                    final at? =>
                      '${at.lat.toStringAsFixed(5)}, '
                          '${at.lng.toStringAsFixed(5)}',
                    null when state.trackLoading && tripId != null => '…',
                    null => lang.alertNoLocation,
                  },
                ),
                if (alert.description(lang) case final description?) ...[
                  const Divider(height: 1),
                  _InfoRow(label: lang.alertDescription, value: description),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _EvidenceRow(alert: alert, state: state),
          const SizedBox(height: AppSpacing.xxl),
          _Actions(alert: alert, tripAvailable: state.tripAvailable),
        ],
      ),
    );
  }

  /// 3 ô chỉ số theo loại cảnh báo: (nhãn, giá trị, đơn vị).
  List<(String, String, String?)> _stats(AppFormat f) {
    final lang = f.lang;
    final speed = alert.speedKmh;
    final speedStat = (
      lang.alertStatSpeed,
      speed == null ? '–' : f.integer(speed),
      lang.unitKmh,
    );
    return switch (alert.type) {
      AlertType.dtc => [
        (lang.alertStatCode, alert.code ?? '–', null),
        speedStat,
        (lang.alertStatFirstSeen, f.time(alert.occurredAt), null),
      ],
      AlertType.lowFuel => [
        (
          lang.alertStatFuelLeft,
          alert.fuelPercent == null ? '–' : f.integer(alert.fuelPercent!),
          lang.unitPercent,
        ),
        (
          lang.alertStatRange,
          alert.fuelPercent == null
              ? '–'
              : f.integer(AlertDetector.rangeKm(alert.fuelPercent!)),
          lang.unitKm,
        ),
        (
          lang.alertStatThreshold,
          f.integer(AlertDetector.lowFuelPercent),
          lang.unitPercent,
        ),
      ],
    };
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.alert});

  final Alert alert;

  @override
  Widget build(BuildContext context) {
    final f = AppFormat.of(context);
    final text = context.textTheme;
    final when = '${f.day(alert.occurredAt)} ${f.time(alert.occurredAt)}';
    return Row(
      spacing: 14,
      children: [
        // ToneAvatar cỡ lớn: 52, bo 16, icon 26.
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: alert.tone.background(context),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: AppIcon(
            alert.icon,
            size: 26,
            color: alert.tone.foreground(context),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                alert.title(f.lang),
                style: text.titleLarge?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                alert.tripId == null
                    ? when
                    : '$when · ${f.lang.alertDuringTrip}',
                style: text.bodySmall?.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bản đồ trong card cao 170: đang tải → nền trống; lỗi / không có điểm →
/// chữ giải thích (+ "Thử lại").
class _MapCard extends StatelessWidget {
  const _MapCard({required this.state, this.tileProvider});

  final AlertDetailState state;
  final TileProvider? tileProvider;

  static const height = 170.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lang = context.lang;
    final Widget child;
    if (state.trackLoading) {
      child = const SizedBox.expand();
    } else if (state.trackFailure case final failure?) {
      child = _Message(
        text: switch (failure) {
          // Điểm chỉ còn trên server mà máy đang không có mạng.
          NoInternetFailure() ||
          TimeoutFailure() => lang.tripDetailRouteOnServer,
          _ => failure.message(context),
        },
        onRetry: () => unawaited(context.read<AlertDetailCubit>().retryTrack()),
      );
    } else if (state.track.isEmpty) {
      child = _Message(text: lang.alertMapNoPoints);
    } else {
      child = Semantics(
        label: lang.alertMapCaption,
        child: AlertMap(
          track: state.track,
          at: state.at,
          color: state.alert!.tone.foreground(context),
          tileProvider: tileProvider,
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: ColoredBox(
        color: colors.surfaceHigh,
        child: SizedBox(height: height, child: child),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text(
            label,
            style: text.bodyMedium?.copyWith(
              color: context.appColors.textMuted,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: text.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bằng chứng: có sự cố → số file (+ đang tải); chưa có → "Ghi nhận sự cố".
/// Bấm → tạo sự cố nếu chưa có rồi mở màn Ghi nhận sự cố.
class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({required this.alert, required this.state});

  final Alert alert;
  final AlertDetailState state;

  Future<void> _open(BuildContext context) async {
    final result = await context.withLoading(
      () => context.read<AlertDetailCubit>().incident(),
    );
    if (!context.mounted) return;
    switch (result) {
      case Ok(value: final id):
        unawaited(context.push(RoutePaths.incident(id)));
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
    final lang = context.lang;
    final hasIncident = alert.incidentId != null;
    final count = state.evidence.length;
    final uploading = state.uploadingCount;
    return ListItemCard(
      onTap: () => unawaited(_open(context)),
      leading: const ToneAvatar(icon: AppIcons.camera, tone: Tone.primary),
      title: hasIncident ? lang.alertEvidenceTitle : lang.alertRecordIncident,
      subtitle: count == 0
          ? lang.incidentEmpty
          : [
              lang.alertEvidenceCount(count),
              if (state.draft)
                lang.alertEvidenceDraft
              else if (uploading > 0)
                lang.alertEvidenceUploading(uploading),
            ].join(' · '),
      trailing: AppIcon(
        AppIcons.chevronRight,
        size: 20,
        color: context.appColors.textMuted,
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.alert, required this.tripAvailable});

  final Alert alert;
  final bool tripAvailable;

  Future<void> _markHandled(BuildContext context) async {
    final result = await context.read<AlertDetailCubit>().markHandled();
    if (result case Err(:final failure) when context.mounted) {
      AppToast.show(context, title: failure.message(context), tone: Tone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final tripId = alert.tripId;
    final handledAt = alert.handledAt;
    return Row(
      spacing: AppSpacing.md,
      children: [
        if (tripId != null && tripAvailable)
          Expanded(
            child: OutlinedButton(
              onPressed: () =>
                  unawaited(context.push(RoutePaths.historyTrip(tripId))),
              child: Text(lang.alertViewTrip),
            ),
          ),
        Expanded(
          child: handledAt == null
              ? FilledButton(
                  onPressed: () => unawaited(_markHandled(context)),
                  child: Text(lang.alertMarkHandled),
                )
              : Center(
                  child: StatusChip(
                    label: lang.alertHandledAt(
                      AppFormat.of(context).time(handledAt),
                    ),
                    tone: Tone.success,
                    icon: AppIcons.check,
                  ),
                ),
        ),
      ],
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            AppIcon(
              AppIcons.alertTriangle,
              size: 40,
              color: context.appColors.error,
            ),
            Text(
              lang.alertNotFound,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium,
            ),
            OutlinedButton(
              onPressed: () => context.go(RoutePaths.alerts),
              child: Text(lang.alertBackToList),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.appColors.textMuted,
            ),
          ),
          if (onRetry case final onRetry?)
            TextButton(
              onPressed: onRetry,
              child: Text(context.lang.commonRetry),
            ),
        ],
      ),
    ),
  );
}
