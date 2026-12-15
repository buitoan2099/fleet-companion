import 'package:fleet_companion/app/bootstrap.dart';
import 'package:fleet_companion/app/config/app_config.dart';
import 'package:fleet_companion/app/config/env.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Ghi đè URL lúc build (CI, thử server khác), ưu tiên hơn `.env.prod`:
/// flutter build apk -t lib/main_prod.dart --dart-define=API_URL=https://…
const _apiOverride = String.fromEnvironment('API_URL');

Future<void> main() async {
  await dotenv.load(fileName: '.env.prod');
  return await bootstrap(
    AppConfig(
      flavor: Flavor.prod,
      apiBaseUrl: _apiOverride.isNotEmpty
          ? _apiOverride
          : requireEnv('API_BASE_URL', file: '.env.prod'),
    ),
  );
}
