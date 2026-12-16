import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/trip/trip.dart';

/// Câu giải thích cho người dùng vì sao chuyến dừng ghi.
String interruptReasonText(AppLocalizations lang, TripInterruptReason reason) =>
    switch (reason) {
      TripInterruptReason.permission => lang.tripInterruptedMessage,
      TripInterruptReason.killed => lang.tripInterruptedKilled,
      TripInterruptReason.terminated => lang.tripInterruptedTerminated,
      TripInterruptReason.error => lang.tripInterruptedError,
      TripInterruptReason.unknown => lang.tripInterruptedUnknown,
    };
