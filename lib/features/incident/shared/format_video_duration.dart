/// `0:42`, `12:05`, `1:02:09` – kiểu trình phát video (phút không đệm 0).
String formatVideoDuration(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  final h = s ~/ 3600;
  final m = s ~/ 60 % 60;
  return h > 0 ? '$h:${two(m)}:${two(s % 60)}' : '$m:${two(s % 60)}';
}
