import 'package:fleet_companion/app/config/env.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('có khoá → trả giá trị', () {
    dotenv.loadFromString(envString: 'API_BASE_URL=https://a.example');
    expect(requireEnv('API_BASE_URL', file: '.env.prod'), 'https://a.example');
  });

  test('thiếu hoặc rỗng → StateError nêu tên khoá và file', () {
    dotenv.loadFromString(envString: 'API_BASE_URL=');
    expect(envValue('API_BASE_URL'), isNull);
    expect(
      () => requireEnv('API_BASE_URL', file: '.env.prod'),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          allOf(contains('API_BASE_URL'), contains('.env.prod.example')),
        ),
      ),
    );
  });
}
