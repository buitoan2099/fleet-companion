import 'dart:async';

import 'package:fleet_companion/features/history/history/bloc/history_bloc.dart';
import 'package:fleet_companion/features/history/history/widgets/trip_tile.dart';
import 'package:fleet_companion/features/history/history/widgets/week_card.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/responsive/readable_inset.dart';
import 'package:fleet_companion/shared/ui/responsive/two_pane.dart';
import 'package:fleet_companion/shared/ui/responsive/window_size.dart';
import 'package:fleet_companion/shared/ui/widgets/empty_state.dart';
import 'package:fleet_companion/shared/ui/widgets/icon_square_button.dart';
import 'package:fleet_companion/shared/ui/widgets/skeleton_list.dart';
import 'package:fleet_companion/shared/ui/widgets/top_bar_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Màn Lịch sử. [HistoryBloc] cấp ở router.
///
/// Đọc lại dữ liệu mỗi khi màn **hiện lên**: lần đầu, chọn lại tab, quay về
/// từ màn chi tiết. Cả hai trường hợp sau Flutter đều báo qua [TickerMode]:
/// khung tab tắt ticker của tab ẩn; Navigator tắt ticker của màn bị che kín.
///
/// Màn rộng ([TwoPane.fits]) + có [detailBuilder]: danh sách trái, chi tiết
/// chuyến đang chọn bên phải (mặc định chuyến đầu), bấm chuyến chỉ đổi pane.
class HistoryPage extends StatefulWidget {
  const HistoryPage({this.detailBuilder, super.key});

  /// Dựng chi tiết một chuyến cho pane phải. Cấp ở router (feature không gọi
  /// DI để tạo Cubit); `null` → luôn mở màn chi tiết riêng.
  final Widget Function(String tripId)? detailBuilder;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  /// Còn dưới khoảng này tới cuối danh sách → tải thêm trang.
  static const _loadMoreExtent = 400.0;

  var _visible = false;

  /// Chuyến người dùng đã chọn ở màn rộng; giữ khi đổi tab (nhánh tab sống).
  String? _selectedId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tab ẩn (`StatefulShellRoute.indexedStack`) / màn bị che (Overlay) nằm
    // trong `TickerMode(enabled: false)` → bật lại = màn vừa hiện lại.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) _refresh();
    _visible = visible;
  }

  void _refresh() => context.read<HistoryBloc>().add(const HistoryRefreshed());

  Future<void> _syncAndReload(BuildContext context) async {
    final bloc = context.read<HistoryBloc>()..add(const HistorySyncRequested());
    // RefreshIndicator cần Future: chờ lượt đồng bộ xong.
    await bloc.stream.firstWhere((s) => !s.syncing, orElse: () => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HistoryBloc, HistoryState>(
          builder: (context, state) {
            final detail = widget.detailBuilder;
            final selected = detail == null ? null : _selectedIn(state);
            return TwoPane.builder(
              primary: (context, {required split}) => LayoutBuilder(
                builder: (context, pane) {
                  final inset = readableInset(pane.maxWidth, ContentWidth.list);
                  // Tiêu đề + nút đồng bộ ghim trên, danh sách cuộn.
                  return TopBarLayout(
                    horizontalPadding: inset,
                    topPadding: AppSpacing.lg,
                    topBar: _Header(syncing: state.syncing),
                    body: RefreshIndicator(
                      onRefresh: () => _syncAndReload(context),
                      child: _list(
                        context,
                        state,
                        inset,
                        split ? selected : null,
                      ),
                    ),
                  );
                },
              ),
              // Chưa có chuyến → không chia. Key theo chuyến: đổi chuyến →
              // dựng lại Cubit chi tiết.
              secondary: selected == null
                  ? null
                  : (_) => KeyedSubtree(
                      key: ValueKey(selected),
                      child: detail!(selected),
                    ),
            );
          },
        ),
      ),
    );
  }

  /// Chuyến hiện ở pane phải: chuyến đã chọn nếu còn trong danh sách, không
  /// thì chuyến đầu. `null` khi chưa có chuyến (khi đó không chia pane).
  String? _selectedIn(HistoryState state) {
    final ids = state.trips.map((t) => t.id);
    return ids.contains(_selectedId) ? _selectedId : ids.firstOrNull;
  }

  /// [selectedId] khác `null` = đang chia 2 pane.
  Widget _list(
    BuildContext context,
    HistoryState state,
    double inset,
    String? selectedId,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < _loadMoreExtent) {
          // Gọi nhiều lần không sao: Bloc bỏ lần thừa (droppable).
          context.read<HistoryBloc>().add(const HistoryMoreRequested());
        }
        return false;
      },
      child: CustomScrollView(
        // Danh sách ngắn vẫn kéo xuống làm mới được.
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(inset, AppSpacing.lg, inset, 0),
            sliver: SliverList.list(
              children: [
                if (state.week case final week?
                    when state.trips.isNotEmpty) ...[
                  WeekCard(week: week),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ],
            ),
          ),
          ..._body(context, state, inset, selectedId),
        ],
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    HistoryState state,
    double inset,
    String? selectedId,
  ) {
    final padding = EdgeInsets.fromLTRB(inset, 0, inset, AppSpacing.xxl);
    if (state.loading) {
      return [SliverPadding(padding: padding, sliver: const SkeletonList())];
    }
    if (state.trips.isEmpty && state.failure != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: padding,
              child: Text(
                state.failure!.message(context),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ];
    }
    if (state.trips.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: padding,
            child: EmptyState(
              illustration: AppIllustrations.emptyTrips,
              title: context.lang.historyEmpty,
              description: context.lang.historyEmptyHint,
              action: FilledButton(
                onPressed: () => context.go(RoutePaths.trip),
                child: Text(context.lang.startTrip),
              ),
            ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: state.trips.length + (state.loadingMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            if (i == state.trips.length) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final trip = state.trips[i];
            return TripTile(
              key: ValueKey(trip.id),
              trip: trip,
              selected: trip.id == selectedId,
              onTap: selectedId != null
                  ? () => setState(() => _selectedId = trip.id)
                  : () => unawaited(
                      context.push(RoutePaths.historyTrip(trip.id)),
                    ),
            );
          },
        ),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.syncing});

  final bool syncing;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Row(
      children: [
        Expanded(
          child: Text(lang.navHistory, style: context.textTheme.headlineSmall),
        ),
        IconSquareButton(
          icon: AppIcons.sync,
          tooltip: lang.syncNow,
          loading: syncing,
          onPressed: () =>
              context.read<HistoryBloc>().add(const HistorySyncRequested()),
        ),
      ],
    );
  }
}
