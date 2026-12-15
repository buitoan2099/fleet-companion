import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Đọc khoá trong file `.env*` đã nạp (`dotenv.load`). Rỗng coi như thiếu.
String? envValue(String key) {
  final value = dotenv.maybeGet(key);
  return value == null || value.isEmpty ? null : value;
}

/// Như [envValue] nhưng bắt buộc: thiếu → dừng ngay lúc mở app với câu dễ
/// hiểu, thay vì mọi request lỗi mạng khó đoán.
String requireEnv(String key, {required String file}) =>
    envValue(key) ??
    (throw StateError('Missing $key in $file (copy $file.example → $file)'));
