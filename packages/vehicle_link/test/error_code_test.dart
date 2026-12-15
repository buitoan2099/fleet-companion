import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Mã lỗi khai báo ở 3 nơi (Dart, Kotlin, Swift) vì Pigeon không sinh hằng chuỗi.
// Test này đọc mã nguồn để chắc ba nơi khớp nhau và native không gõ chuỗi tay.

const _dartFile = 'lib/src/vehicle_link_error_code.dart';
const _kotlinFile =
    'android/src/main/kotlin/com/demo/vehicle_link/ErrorCode.kt';
const _swiftFile = 'ios/vehicle_link/Sources/vehicle_link/ErrorCode.swift';

Set<String> _codes(String path, RegExp pattern) => pattern
    .allMatches(File(path).readAsStringSync())
    .map((m) => m.group(1)!)
    .toSet();

/// File native viết tay (bỏ file Pigeon sinh `*.g.kt` / `*.g.swift`).
Iterable<File> _nativeSources() =>
    [
      Directory('android/src/main'),
      Directory('ios/vehicle_link/Sources'),
    ].expand(
      (dir) => dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.kt') || f.path.endsWith('.swift'))
          .where((f) => !f.path.contains('.g.')),
    );

void main() {
  final dart = _codes(_dartFile, RegExp(r"static const \w+ = '([A-Z_]+)'"));

  test('bản Dart có mã (test tự kiểm tra)', () {
    expect(dart, isNotEmpty);
  });

  test('Kotlin khai báo đúng bộ mã như Dart', () {
    expect(_codes(_kotlinFile, RegExp(r'const val \w+ = "([A-Z_]+)"')), dart);
  });

  test('Swift khai báo đúng bộ mã như Dart', () {
    expect(_codes(_swiftFile, RegExp(r'static let \w+ = "([A-Z_]+)"')), dart);
  });

  test('native không gõ chuỗi mã trực tiếp khi ném lỗi', () {
    final literal = RegExp(r'(FlutterError\(|PigeonError\(code:)\s*"');
    final bad = [
      for (final f in _nativeSources())
        for (final (i, line) in f.readAsLinesSync().indexed)
          if (literal.hasMatch(line)) '${f.path}:${i + 1}',
    ];
    expect(bad, isEmpty, reason: 'Dùng ErrorCode.<mã> thay cho chuỗi');
  });
}
