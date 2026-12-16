import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';

/// Icon, tone, chữ của một cảnh báo – dùng chung
/// cho tile, toast, màn chi tiết.
extension AlertPresentation on Alert {
  String get icon => switch (type) {
    AlertType.dtc => AppIcons.obdDevice,
    AlertType.lowFuel => AppIcons.fuel,
  };

  Tone get tone => switch (type) {
    AlertType.dtc => Tone.primary,
    AlertType.lowFuel => Tone.neutral,
  };

  String title(AppLocalizations lang) => switch (type) {
    AlertType.dtc => lang.alertFaultCode(code ?? ''),
    AlertType.lowFuel => lang.alertLowFuel,
  };

  /// Một dòng mô tả; `null` khi không có dữ liệu để nói thêm.
  String? description(AppLocalizations lang) {
    final fuel = fuelPercent;
    return switch (type) {
      AlertType.dtc => lang.alertDtcDescription(code ?? ''),
      AlertType.lowFuel when fuel != null => lang.alertLowFuelDetail(
        fuel.round(),
        AlertDetector.rangeKm(fuel),
      ),
      AlertType.lowFuel => null,
    };
  }
}
