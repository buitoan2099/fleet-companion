import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/alerts/alerts/bloc/alerts_cubit.dart';
import 'package:fleet_companion/features/alerts/alerts/widgets/alert_tile.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/app_format.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:fleet_companion/shared/ui/widgets/app_segmented.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:fleet_companion/shared/ui/widgets/empty_state.dart';
import 'package:fleet_companion/shared/ui/widgets/section_title.dart';
import 'package:fleet_companion/shared/ui/widgets/skeleton_list.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:fleet_companion/shared/ui/widgets/top_bar_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Màn Cảnh báo. [AlertsCubit] cấp ở router.
///
/// Sự cố trộn vào "Tất cả" và có tab riêng; ô sự cố do [incidentTileBuilder]
/// dựng (feature incident, router lắp vào – feature không import chéo).
/// `null` → không hiện sự cố, không có tab "Sự cố".
class AlertsPage extends StatelessWidget {
  const AlertsPage({this.incidentTileBuilder, super.key});

  final Widget Function(BuildContext context, IncidentOverview item)?
  incidentTileBuilder;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final incidents = incidentTileBuilder;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AlertsCubit, AlertsState>(
          // Tiêu đề + tab lọc ghim trên, chỉ danh sách cuộn.
          builder: (context, state) => TopBarLayout(
            topPadding: AppSpacing.lg,
            topBar: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                _Header(enabled: state.hasUnread),
                AppSegmented(
                  items: [
                    lang.alertsFilterAll,
                    lang.alertsFilterUnread,
                    if (incidents != null) lang.alertsFilterIncidents,
                  ],
                  selectedIndex: state.tab.index,
                  onChanged: (i) =>
                      context.read<AlertsCubit>().setTab(AlertsTab.values[i]),
                ),
              ],
            ),
            body: CustomScrollView(slivers: _body(context, state)),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, AlertsState state) {
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.screenH,
      AppSpacing.lg,
      AppSpacing.screenH,
      AppSpacing.xxl,
    );
    final lang = context.lang;
    if (state.loading) {
      return const [SliverPadding(padding: padding, sliver: SkeletonList())];
    }
    final tile = incidentTileBuilder;
    final entries = [
      for (final e in state.visible)
        if (e is AlertEntry || tile != null) e,
    ];
    final Widget? message = switch ((state.tab, state.failure)) {
      _ when entries.isNotEmpty => null,
      (_, final failure?) => Text(
        failure.message(context),
        textAlign: TextAlign.center,
      ),
      (AlertsTab.all, _) => EmptyState(
        illustration: AppIllustrations.noAlerts,
        title: lang.alertsEmpty,
        description: lang.alertsEmptyHint,
      ),
      (AlertsTab.unread, _) => Text(
        lang.alertsUnreadEmpty,
        textAlign: TextAlign.center,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.appColors.textMuted,
        ),
      ),
      (AlertsTab.incidents, _) => EmptyState(
        illustration: AppIllustrations.noAlerts,
        title: lang.incidentListEmpty,
        description: lang.incidentListEmptyHint,
      ),
    };
    if (message != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: padding,
            child: Center(child: message),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: padding,
        sliver: SliverList.list(children: _grouped(context, entries, tile)),
      ),
    ];
  }

  /// Tiêu đề ngày (Hôm nay / Hôm qua / dd/MM) trước nhóm đầu của mỗi ngày.
  List<Widget> _grouped(
    BuildContext context,
    List<AlertsEntry> entries,
    Widget Function(BuildContext, IncidentOverview)? tile,
  ) {
    final f = AppFormat.of(context);
    final children = <Widget>[];
    String? day;
    for (final entry in entries) {
      final d = f.day(entry.at);
      if (d != day) {
        if (day != null) children.add(const SizedBox(height: AppSpacing.lg));
        children
          ..add(SectionTitle(d))
          ..add(const SizedBox(height: AppSpacing.sm));
        day = d;
      } else {
        children.add(const SizedBox(height: 10));
      }
      children.add(switch (entry) {
        AlertEntry(:final alert) => _SwipeToRead(
          key: ValueKey('alert-${alert.id}'),
          alert: alert,
        ),
        IncidentEntry(:final item) => KeyedSubtree(
          key: ValueKey('incident-${item.incident.id}'),
          child: tile!(context, item),
        ),
      });
    }
    return children;
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.enabled});

  /// Còn cảnh báo chưa đọc.
  final bool enabled;

  Future<void> _markAllRead(BuildContext context) async {
    final result = await context.read<AlertsCubit>().markAllRead();
    if (result case Err(:final failure) when context.mounted) {
      AppToast.show(context, title: failure.message(context), tone: Tone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Row(
      children: [
        Expanded(
          child: Text(lang.navAlerts, style: context.textTheme.headlineSmall),
        ),
        Semantics(
          button: true,
          enabled: enabled,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: enabled ? () => unawaited(_markAllRead(context)) : null,
            // Vùng chạm tối thiểu 44 (chip thấp hơn).
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                widthFactor: 1,
                child: Opacity(
                  opacity: enabled ? 1 : 0.5,
                  child: StatusChip(
                    label: lang.alertsMarkAllRead,
                    icon: AppIcons.check,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Vuốt trái tile chưa đọc → đánh dấu đã đọc. Tile ở lại danh sách (mờ đi)
/// nên `confirmDismiss` trả `false`.
class _SwipeToRead extends StatelessWidget {
  const _SwipeToRead({required this.alert, super.key});

  final Alert alert;

  @override
  Widget build(BuildContext context) {
    final tile = AlertTile(
      alert: alert,
      onTap: () => unawaited(context.push(RoutePaths.alert(alert.id))),
    );
    if (alert.read) return tile;
    final colors = context.appColors;
    return Dismissible(
      key: ValueKey('swipe-${alert.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await context.read<AlertsCubit>().markRead(alert.id);
        return false;
      },
      background: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceHigh,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xl),
            child: AppIcon(
              AppIcons.check,
              color: colors.success,
              semanticLabel: context.lang.alertSwipeRead,
            ),
          ),
        ),
      ),
      child: tile,
    );
  }
}
