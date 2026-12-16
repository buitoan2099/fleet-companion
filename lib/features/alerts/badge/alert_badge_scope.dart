import 'dart:async';

import 'package:fleet_companion/features/alerts/badge/bloc/alert_badge_cubit.dart';
import 'package:fleet_companion/features/alerts/shared/alert_presentation.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Bọc khung tab: dựng lại khi số chưa đọc đổi ([builder] nhận số đó) và hiện
/// toast khi có cảnh báo mới (bấm → màn Chi tiết cảnh báo). Cần [AlertBadgeCubit] phía trên.
class AlertBadgeScope extends StatelessWidget {
  const AlertBadgeScope({required this.builder, super.key});

  final Widget Function(BuildContext context, int unread) builder;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AlertBadgeCubit, AlertBadgeState>(
      listenWhen: (a, b) => b.latest != null && a.latest != b.latest,
      listener: (context, state) {
        final alert = state.latest!;
        final lang = context.lang;
        AppToast.show(
          context,
          title: alert.title(lang),
          message: alert.description(lang),
          tone: alert.tone,
          icon: alert.icon,
          onTap: () => unawaited(context.push(RoutePaths.alert(alert.id))),
        );
      },
      buildWhen: (a, b) => a.unread != b.unread,
      builder: (context, state) => builder(context, state.unread),
    );
  }
}
