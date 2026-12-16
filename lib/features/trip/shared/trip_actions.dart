import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/error/failure_message.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/navigation/route_paths.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Bắt đầu / ghi tiếp / kết thúc chuyến – dùng chung cho tab Chuyến đi và màn
/// đang ghi (cùng luồng quyền, loading, báo lỗi).
abstract final class TripActions {
  /// Thiếu quyền → màn xin quyền (đã gồm bước quyền thông báo); đủ → hỏi quyền thông
  /// báo nếu còn hỏi được → bắt đầu → màn đang ghi ([openRecording] `false`:
  /// nơi gọi đã tự hiện bản đồ, vd pane phải trên màn rộng).
  static Future<void> start(
    BuildContext context, {
    bool openRecording = true,
  }) async {
    final cubit = context.read<TripCubit>();
    if (!await _ensureLocation(context, cubit)) return;
    if (!context.mounted) return;
    final result = await context.withLoading(
      () => cubit.start(_settings(context)),
    );
    if (!context.mounted) return;
    switch (result) {
      case Ok() when openRecording:
        unawaited(context.push(RoutePaths.tripRecording));
      case Ok():
        break;
      case Err(:final failure):
        _showError(context, failure);
    }
  }

  /// Ghi tiếp chuyến đang gián đoạn (cùng chuyến, điểm mới nối tiếp). Mất quyền
  /// vị trí → mở màn xin quyền trước (bị chặn hẳn → màn này chỉ còn "Mở Cài đặt").
  static Future<void> resume(BuildContext context) async {
    final cubit = context.read<TripCubit>();
    if (!await _ensureLocation(context, cubit)) return;
    if (!context.mounted) return;
    final result = await context.withLoading(
      () => cubit.resume(_settings(context)),
    );
    if (!context.mounted) return;
    if (result case Err(:final failure)) _showError(context, failure);
  }

  /// Hỏi xác nhận rồi kết thúc. Màn đang ghi tự đóng khi trạng thái về `null`.
  static Future<void> confirmEnd(BuildContext context) async {
    final lang = context.lang;
    final colors = context.appColors;
    final cubit = context.read<TripCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.tripEndConfirmTitle),
        content: Text(lang.tripEndConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(lang.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: colors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(lang.endTrip),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !context.mounted) return;
    final result = await context.withLoading(cubit.stop);
    if (!context.mounted) return;
    if (result case Err(:final failure)) _showError(context, failure);
  }

  /// Màn Ghi nhận sự cố cho sự cố mới, gắn sẵn chuyến hiện tại + điểm GPS cuối.
  static Future<void> reportIncident(BuildContext context) async {
    final state = context.read<TripCubit>().state;
    final last = state.points.lastOrNull;
    final uri = Uri(
      path: RoutePaths.incidentNew,
      queryParameters: {
        'tripId': ?state.status?.id,
        if (last != null) 'lat': '${last.lat}',
        if (last != null) 'lng': '${last.lng}',
      },
    );
    await context.push(uri.toString());
  }

  static Future<bool> _ensureLocation(
    BuildContext context,
    TripCubit cubit,
  ) async {
    if (await cubit.hasLocationPermission()) {
      await cubit.askNotificationsIfNeeded();
      return true;
    }
    if (!context.mounted) return false;
    final granted = await context.push<bool>(RoutePaths.locationPermission);
    return granted ?? false;
  }

  /// Chữ thông báo nền (Android) theo ngôn ngữ app, không theo ngôn ngữ máy.
  static TripSettings _settings(BuildContext context) {
    final lang = context.lang;
    return TripSettings(
      notificationTitle: lang.tripNotificationTitle,
      notificationText: lang.tripNotificationText,
      stopLabel: lang.tripNotificationStop,
      interruptedTitle: lang.tripInterruptedTitle,
      interruptedText: lang.tripInterruptedNotificationText,
    );
  }

  static void _showError(BuildContext context, Failure failure) =>
      AppToast.show(context, title: failure.message(context), tone: Tone.error);
}
