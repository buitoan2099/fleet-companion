import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/widgets/inline_stat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Tốc độ · Quãng đường · TB của chuyến hiện tại (tab Chuyến đi + màn đang ghi).
class TripStatsRow extends StatelessWidget {
  const TripStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final integer = NumberFormat.decimalPattern(locale);
    final oneDecimal = NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = 1
      ..maximumFractionDigits = 1;

    // Selector trả chữ hiển thị → chỉ rebuild khi số đổi.
    return BlocSelector<TripCubit, TripScreenState, (String, String, String)>(
      selector: (s) => (
        s.metrics.currentSpeedKmh == null
            ? '–'
            : integer.format(s.metrics.currentSpeedKmh!.round()),
        oneDecimal.format(s.metrics.distanceKm),
        s.metrics.avgSpeedKmh == null
            ? '–'
            : integer.format(s.metrics.avgSpeedKmh!.round()),
      ),
      builder: (context, v) => Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: InlineStat(
              label: lang.speed,
              value: v.$1,
              unit: lang.unitKmh,
            ),
          ),
          Expanded(
            child: InlineStat(
              label: lang.distance,
              value: v.$2,
              unit: lang.unitKm,
            ),
          ),
          Expanded(
            child: InlineStat(
              label: lang.tripAverage,
              value: v.$3,
              unit: lang.unitKmh,
            ),
          ),
        ],
      ),
    );
  }
}
