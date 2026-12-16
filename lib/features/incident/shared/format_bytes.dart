import 'package:intl/intl.dart';

/// "486 MB", "1,2 MB", "820 KB" theo locale.
String formatBytes(int bytes, String locale) {
  const kb = 1024;
  const mb = kb * 1024;
  if (bytes < mb) {
    return '${NumberFormat('#,##0', locale).format((bytes / kb).ceil())} KB';
  }
  final value = bytes / mb;
  final pattern = value < 10 ? '#,##0.0' : '#,##0';
  return '${NumberFormat(pattern, locale).format(value)} MB';
}
