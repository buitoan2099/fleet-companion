import 'dart:io';

import 'package:fleet_companion/app/bootstrap.dart';
import 'package:fleet_companion/app/config/app_config.dart';
import 'package:fleet_companion/app/config/env.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Ghi đè URL khi chạy trên máy thật / trỏ server khác, ưu tiên hơn `.env`:
/// flutter run -t lib/main_dev.dart --dart-define=API_URL=http://192.168.x.x:8081
const _apiOverride = String.fromEnvironment('API_URL');

Future<void> main() async {
  await dotenv.load();
  return await bootstrap(
    AppConfig(
      flavor: Flavor.dev,
      apiBaseUrl: _apiOverride.isNotEmpty
          ? _apiOverride
          // Android emulator gọi máy Mac qua 10.0.2.2, iOS simulator dùng localhost.
          : requireEnv(
              Platform.isAndroid ? 'API_ANDROID_BASE_URL' : 'API_IOS_BASE_URL',
              file: '.env',
            ),
    ),
  );
}
