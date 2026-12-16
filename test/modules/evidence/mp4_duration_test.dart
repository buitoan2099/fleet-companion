import 'dart:io';

import 'package:fleet_companion/modules/evidence/data/sources/local/mp4_duration.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/mp4_boxes.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('mp4'));
  tearDown(() => dir.delete(recursive: true));

  Future<Duration?> durationOf(List<int> bytes) async {
    final f = File('${dir.path}/v.mp4');
    await f.writeAsBytes(bytes);
    return await mp4Duration(f);
  }

  test('moov ở cuối file (kiểu camera): nhảy qua mdat, đọc mvhd v0', () async {
    final d = await durationOf([
      ...box('ftyp', 'isom'.codeUnits),
      ...box('mdat', List.filled(5000, 7)),
      ...box('moov', mvhdV0(timescale: 1000, units: 42500)),
    ]);
    expect(d, const Duration(milliseconds: 42500));
  });

  test('mvhd v1 (64 bit) + moov có hộp khác đứng trước mvhd', () async {
    final d = await durationOf([
      ...box('ftyp', 'qt  '.codeUnits),
      ...box('moov', [
        ...box('udta', List.filled(20, 0)),
        ...mvhdV1(timescale: 600, units: 600 * 3725),
      ]),
    ]);
    expect(d, const Duration(hours: 1, minutes: 2, seconds: 5));
  });

  test('mdat 64 bit (size = 1): đọc largesize để nhảy đúng', () async {
    const payload = 3000;
    final mdat = [
      ...u32(1),
      ...'mdat'.codeUnits,
      ...u64(16 + payload),
      ...List.filled(payload, 0),
    ];
    final d = await durationOf([
      ...mdat,
      ...box('moov', mvhdV0(timescale: 90000, units: 90000 * 7)),
    ]);
    expect(d, const Duration(seconds: 7));
  });

  test('không phải MP4 (WebM), file hỏng, thiếu thời lượng → null', () async {
    expect(await durationOf([0x1A, 0x45, 0xDF, 0xA3, 1, 2, 3, 4, 5]), isNull);
    // Hộp khai size nhỏ hơn header → dừng, không lặp mãi.
    expect(await durationOf([...u32(4), ...'free'.codeUnits]), isNull);
    expect(
      await durationOf(box('moov', mvhdV0(timescale: 0, units: 10))),
      isNull,
    );
    // moov bị cắt giữa chừng.
    final cut = box('moov', mvhdV0(timescale: 1000, units: 5000));
    expect(await durationOf(cut.sublist(0, 20)), isNull);
  });

  test('file không tồn tại → null, không ném', () async {
    expect(await mp4Duration(File('${dir.path}/none.mp4')), isNull);
  });
}
