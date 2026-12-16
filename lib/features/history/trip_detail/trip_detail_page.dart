import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/history/trip_detail/bloc/trip_detail_cubit.dart';
import 'package:fleet_companion/features/history/trip_detail/widgets/speed_chart.dart';
import 'package:fleet_companion/features/history/trip_detail/widgets/trip_route_map.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/widgets/app_card.dart';
import 'package:fleet_companion/shared/ui/widgets/app_top_bar.dart';
import 'package:fleet_companion/shared/ui/widgets/detail_stat.dart';
import 'package:fleet_companion/shared/ui/widgets/list_item_card.dart';
import 'package:fleet_companion/shared/ui/widgets/section_title.dart';
import 'package:fleet_companion/shared/ui/widgets/tone_avatar.dart';
import 'package:fleet_companion/shared/ui/widgets/top_bar_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';

/// Chi tiết chuyến (ngoài khung tab). [TripDetailCubit] cấp ở router
/// (đã gọi `open(id)`).
class TripDetailPage extends StatelessWidget {
  const TripDetailPage({this.tileProvider, this.showBack = true, super.key});

  /// `false` khi nằm ở pane phải của Lịch sử (màn rộng): không có gì để quay lại.
  final bool showBack;

  /// Chỉ test truyền (bản đồ không tải ảnh nền qua mạng).
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<TripDetailCubit, TripDetailState>(
          builder: (context, state) {
            final trip = state.trip;
            if (trip == null) {
              return TopBarLayout(
                topBar: AppTopBar(title: '', subtitle: '', showBack: showBack),
                body: state.tripLoaded
                    ? _Message(text: context.lang.tripDetailNotFound)
                    : const Center(child: CircularProgressIndicator()),
              );
            }
            return _Content(
              trip: trip,
              state: state,
              tileProvider: tileProvider,
              showBack: showBack,
            );
          },
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.trip,
    required this.state,
    required this.showBack,
    this.tileProvider,
  });

  final TripSummary trip;
  final TripDetailState state;
  final TileProvider? tileProvider;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final f = AppFormat.of(context);
    final lang = f.lang;
    final profile = state.profile;
    final end = trip.endedAt;
    return TopBarLayout(
      topBar: AppTopBar(
        title: lang.historyTripTitle(f.time(trip.startedAt)),
        subtitle:
            '${f.day(trip.startedAt)} · ${f.time(trip.startedAt)}'
            '${end == null ? '' : ' – ${f.time(end)}'}',
        showBack: showBack,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.lg,
          AppSpacing.screenH,
          AppSpacing.xxxl,
        ),
        children: [
          if (trip.interruptReason != null) ...[
            _Banner(text: lang.tripDetailInterrupted),
            const SizedBox(height: AppSpacing.lg),
          ],
          _MapCard(state: state, tileProvider: tileProvider),
          const SizedBox(height: AppSpacing.lg),
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: DetailStat(
                  label: lang.distance,
                  value: f.oneDecimal(trip.distanceKm),
                  unit: lang.unitKm,
                ),
              ),
              Expanded(
                child: DetailStat(
                  label: lang.tripDetailDuration,
                  value: trip.duration == null
                      ? '–'
                      : f.integer(trip.duration!.inMinutes),
                  unit: lang.unitMinutes,
                ),
              ),
              Expanded(
                child: DetailStat(
                  label: lang.tripDetailMaxSpeed,
                  value: profile?.maxSpeedKmh == null
                      ? '–'
                      : f.integer(profile!.maxSpeedKmh!),
                  unit: lang.unitKmh,
                ),
              ),
              Expanded(
                child: DetailStat(
                  label: lang.tripAverage,
                  value: trip.avgSpeedKmh == null
                      ? '–'
                      : f.integer(trip.avgSpeedKmh!),
                  unit: lang.unitKmh,
                ),
              ),
            ],
          ),
          if (profile != null && profile.speeds.length >= 2) ...[
            const SizedBox(height: AppSpacing.lg),
            _SpeedCard(trip: trip, profile: profile),
          ],
          const SizedBox(height: AppSpacing.lg),
          _SyncRow(trip: trip, profile: profile),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final error = context.appColors.error;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            AppIcon(AppIcons.alertTriangle, size: 18, color: error),
            Expanded(
              child: Text(
                text,
                style: context.textTheme.bodyMedium?.copyWith(color: error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Khung bản đồ cao 200, bo 20: đang tải → nền trống; lỗi / không có điểm →
/// chữ giải thích (+ "Thử lại").
class _MapCard extends StatelessWidget {
  const _MapCard({required this.state, this.tileProvider});

  final TripDetailState state;
  final TileProvider? tileProvider;

  static const height = 200.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final route = state.profile?.route;
    final Widget child;
    if (state.trackLoading) {
      child = const SizedBox.expand();
    } else if (state.trackFailure case final failure?) {
      child = _Message(
        text: switch (failure) {
          // Điểm chỉ còn trên server mà máy đang không có mạng.
          NoInternetFailure() ||
          TimeoutFailure() => context.lang.tripDetailRouteOnServer,
          _ => failure.message(context),
        },
        onRetry: () => unawaited(context.read<TripDetailCubit>().loadTrack()),
      );
    } else if (route == null || route.isEmpty) {
      child = _Message(text: context.lang.tripDetailNoPoints);
    } else {
      child = TripRouteMap(route: route, tileProvider: tileProvider);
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

class _SpeedCard extends StatelessWidget {
  const _SpeedCard({required this.trip, required this.profile});

  final TripSummary trip;
  final TrackProfile profile;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final small = context.textTheme.bodySmall?.copyWith(
      color: colors.textMuted,
    );
    final avg = trip.avgSpeedKmh;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: SectionTitle(lang.tripDetailSpeedOverTime)),
              if (avg != null)
                Text(lang.tripDetailAvgSpeed(avg.round()), style: small),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SpeedChart(samples: profile.speeds, maxKmh: profile.maxSpeedKmh),
          const SizedBox(height: AppSpacing.sm),
          Text(lang.tripDetailChartCaption, style: small),
        ],
      ),
    );
  }
}

class _SyncRow extends StatelessWidget {
  const _SyncRow({required this.trip, required this.profile});

  final TripSummary trip;
  final TrackProfile? profile;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final p = profile;
    final subtitle = p == null || p.originalCount == 0
        ? null
        : lang.tripDetailSimplified(p.originalCount, p.route.length);
    if (trip.synced) {
      return ListItemCard(
        leading: const ToneAvatar(icon: AppIcons.check, tone: Tone.success),
        title: lang.tripDetailSynced,
        subtitle: subtitle,
      );
    }
    return ListItemCard(
      leading: const ToneAvatar(icon: AppIcons.cloudOff, tone: Tone.warning),
      title: lang.tripDetailPendingSync,
      subtitle: subtitle,
      trailing: TextButton(
        onPressed: () => unawaited(context.read<TripDetailCubit>().syncNow()),
        child: Text(lang.commonRetry),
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
