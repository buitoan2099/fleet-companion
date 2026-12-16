import 'dart:io';
import 'dart:typed_data';

/// Thời lượng video MP4 / MOV / M4V / 3GP (cùng cấu trúc hộp ISO BMFF):
/// đọc `moov/mvhd` (timescale + duration). `null` khi không phải định dạng
/// này (WebM, MKV…) hoặc file hỏng.
///
/// Chỉ đọc header của các hộp rồi nhảy qua (`setPosition`) – không đọc dữ liệu
/// video. Camera hay ghi `moov` ở **cuối** file nên phải duyệt hết hộp cấp
/// cao nhất; file 1 GB vẫn chỉ vài chục lần đọc 8–16 byte.
Future<Duration?> mp4Duration(File file) async {
  RandomAccessFile? raf;
  try {
    raf = await file.open();
    final length = await raf.length();
    final moov = await _findBox(raf, 'moov', 0, length);
    if (moov == null) return null;
    final mvhd = await _findBox(raf, 'mvhd', moov.start, moov.end);
    if (mvhd == null) return null;
    await raf.setPosition(mvhd.start);
    final head = await raf.read(4);
    if (head.length < 4) return null;
    final version = head[0];
    // v0: created(4) modified(4) timescale(4) duration(4)
    // v1: created(8) modified(8) timescale(4) duration(8)
    await raf.setPosition(mvhd.start + 4 + (version == 1 ? 16 : 8));
    final body = ByteData.sublistView(await raf.read(version == 1 ? 12 : 8));
    if (body.lengthInBytes < (version == 1 ? 12 : 8)) return null;
    final timescale = body.getUint32(0);
    final units = version == 1 ? body.getUint64(4) : body.getUint32(4);
    // Không biết thời lượng (luồng phân mảnh) ghi toàn bit 1.
    if (timescale == 0 || units == 0 || units == 0xFFFFFFFF) return null;
    return Duration(microseconds: units * 1000000 ~/ timescale);
  } on FileSystemException {
    return null;
  } finally {
    await raf?.close();
  }
}

/// Nội dung (sau header) của hộp [type] đầu tiên nằm trong `[from, to)`.
Future<({int start, int end})?> _findBox(
  RandomAccessFile raf,
  String type,
  int from,
  int to,
) async {
  var pos = from;
  while (pos + 8 <= to) {
    await raf.setPosition(pos);
    final header = await raf.read(8);
    if (header.length < 8) return null;
    final view = ByteData.sublistView(header);
    var size = view.getUint32(0);
    final name = String.fromCharCodes(header, 4, 8);
    var headerSize = 8;
    if (size == 1) {
      // 64 bit: hộp > 4 GB (mdat của video dài).
      final large = await raf.read(8);
      if (large.length < 8) return null;
      size = ByteData.sublistView(large).getUint64(0);
      headerSize = 16;
    } else if (size == 0) {
      size = to - pos; // hộp kéo tới hết file
    }
    if (size < headerSize) return null; // hỏng → dừng, không lặp mãi
    if (name == type) return (start: pos + headerSize, end: pos + size);
    pos += size;
  }
  return null;
}
