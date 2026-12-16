import 'package:fleet_companion/features/incident/shared/format_video_duration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('m:ss dưới 1 giờ, h:mm:ss từ 1 giờ, âm → 0:00', () {
    expect(formatVideoDuration(const Duration(seconds: 42)), '0:42');
    expect(
      formatVideoDuration(const Duration(minutes: 12, seconds: 5)),
      '12:05',
    );
    expect(
      formatVideoDuration(const Duration(hours: 1, minutes: 2, seconds: 9)),
      '1:02:09',
    );
    expect(formatVideoDuration(const Duration(seconds: -3)), '0:00');
  });
}
