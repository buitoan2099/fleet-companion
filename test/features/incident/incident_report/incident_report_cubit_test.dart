import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/incident/incident_report/bloc/incident_report_cubit.dart';
import 'package:fleet_companion/features/incident/upload_indicator/bloc/upload_indicator_cubit.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/media/media_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockEvidence extends Mock implements EvidenceRepository;

class _MockPicker extends Mock implements MediaPicker;

final _t0 = DateTime.utc(2026, 12, 10, 9);

Evidence _file(
  String id,
  EvidenceState state, {
  EvidenceKind kind = EvidenceKind.photo,
}) => Evidence(
  id: id,
  incidentId: 'inc',
  fileName: '$id.jpg',
  kind: kind,
  sizeBytes: 10,
  state: state,
  uploadedBytes: 0,
  createdAt: _t0,
);

void main() {
  late _MockEvidence evidence;
  late _MockPicker picker;
  late StreamController<List<Evidence>> files;

  setUpAll(() => registerFallbackValue(EvidenceKind.photo));

  setUp(() {
    evidence = _MockEvidence();
    picker = _MockPicker();
    files = StreamController.broadcast();
    when(() => evidence.watchIncident(any())).thenAnswer(
      (_) => Stream.value(
        Incident(id: 'inc', type: IncidentType.other, occurredAt: _t0),
      ),
    );
    when(() => evidence.watchEvidence(any())).thenAnswer((_) => files.stream);
    when(() => evidence.updateNote(any(), any()))
        .thenAnswer((_) async => const Ok(unit));
  });

  tearDown(() => files.close());

  IncidentReportCubit build() => IncidentReportCubit(evidence, picker);

  blocTest<IncidentReportCubit, IncidentReportState>(
    'create → tạo sự cố gắn chuyến + vị trí rồi nghe thông tin và file',
    setUp: () => when(
      () => evidence.createIncident(
        type: IncidentType.other,
        tripId: 't1',
        lat: 10.5,
        lng: 106.7,
      ),
    ).thenAnswer((_) async => const Ok('inc')),
    build: build,
    act: (c) async {
      await c.create(tripId: 't1', lat: 10.5, lng: 106.7);
      await pumpEventQueue();
      files.add([_file('a', EvidenceState.verified)]);
      await pumpEventQueue();
    },
    verify: (c) {
      expect(c.state.incidentId, 'inc');
      expect(c.state.incident?.type, IncidentType.other);
      expect(c.state.evidence.single.id, 'a');
      expect(c.state.verifiedCount, 1);
    },
  );

  blocTest<IncidentReportCubit, IncidentReportState>(
    'tạo lỗi → openFailure',
    setUp: () =>
        when(() => evidence.createIncident(type: IncidentType.other))
            .thenAnswer((_) async => const Err(StorageFailure('disk'))),
    build: build,
    act: (c) => c.create(),
    expect: () => [
      isA<IncidentReportState>().having(
        (s) => s.openFailure,
        'openFailure',
        isA<StorageFailure>(),
      ),
    ],
  );

  group('capture', () {
    blocTest<IncidentReportCubit, IncidentReportState>(
      'chụp xong → addFile; khoá nút trong lúc chụp',
      setUp: () {
        when(() => picker.takePhoto())
            .thenAnswer((_) async => const Ok('/tmp/p.jpg'));
        when(
          () => evidence.addFile(
            incidentId: 'inc',
            sourcePath: '/tmp/p.jpg',
            kind: EvidenceKind.photo,
          ),
        ).thenAnswer((_) async => Ok(_file('p', EvidenceState.hashing)));
      },
      build: build,
      act: (c) async {
        c.open('inc');
        await c.capture(EvidenceKind.photo);
      },
      verify: (c) {
        verify(
          () => evidence.addFile(
            incidentId: 'inc',
            sourcePath: '/tmp/p.jpg',
            kind: EvidenceKind.photo,
          ),
        ).called(1);
        expect(c.state.capturing, isFalse);
      },
    );

    test('huỷ camera → Ok(null), không thêm file', () async {
      when(() => picker.recordVideo()).thenAnswer((_) async => const Ok(null));
      final c = build()..open('inc');

      expect(await c.capture(EvidenceKind.video), const Ok<Evidence?>(null));
      verifyNever(
        () => evidence.addFile(
          incidentId: any(named: 'incidentId'),
          sourcePath: any(named: 'sourcePath'),
          kind: any(named: 'kind'),
        ),
      );
      await c.close();
    });

    test('camera lỗi → Err để UI báo', () async {
      when(() => picker.takePhoto()).thenAnswer(
        (_) async => const Err(NativeFailure('camera_access_denied')),
      );
      final c = build()..open('inc');

      expect(await c.capture(EvidenceKind.photo), isA<Err<Evidence?>>());
      await c.close();
    });
  });

  group('pickFromLibrary', () {
    const mb = 1 << 20;
    void stubAdd() => when(
      () => evidence.addFile(
        incidentId: any(named: 'incidentId'),
        sourcePath: any(named: 'sourcePath'),
        kind: any(named: 'kind'),
      ),
    ).thenAnswer((_) async => Ok(_file('x', EvidenceState.hashing)));

    test('thêm từng file đúng loại, bỏ file quá giới hạn', () async {
      stubAdd();
      when(() => picker.pickFromLibrary(limit: any(named: 'limit'))).thenAnswer(
        (_) async => const Ok([
          PickedMedia(path: '/a.jpg', isVideo: false, bytes: 2 * mb),
          PickedMedia(path: '/b.mp4', isVideo: true, bytes: 30 * mb),
          PickedMedia(
            path: '/c.jpg',
            isVideo: false,
            bytes: (IncidentReportCubit.maxLibraryFileMb + 1) * mb,
          ),
        ]),
      );
      final c = build()..open('inc');

      final result = await c.pickFromLibrary();

      expect(result.valueOrNull, (added: 2, tooLarge: 1, overLimit: 0));
      verify(
        () => evidence.addFile(
          incidentId: 'inc',
          sourcePath: '/a.jpg',
          kind: EvidenceKind.photo,
        ),
      ).called(1);
      verify(
        () => evidence.addFile(
          incidentId: 'inc',
          sourcePath: '/b.mp4',
          kind: EvidenceKind.video,
        ),
      ).called(1);
      verifyNever(
        () => evidence.addFile(
          incidentId: any(named: 'incidentId'),
          sourcePath: '/c.jpg',
          kind: any(named: 'kind'),
        ),
      );
      expect(c.state.capturing, isFalse);
      await c.close();
    });

    test('đúng bằng giới hạn vẫn nhận', () async {
      stubAdd();
      when(() => picker.pickFromLibrary(limit: any(named: 'limit'))).thenAnswer(
        (_) async => const Ok([
          PickedMedia(
            path: '/a.mp4',
            isVideo: true,
            bytes: IncidentReportCubit.maxLibraryFileMb * mb,
          ),
        ]),
      );
      final c = build()..open('inc');

      expect((await c.pickFromLibrary()).valueOrNull, (
        added: 1,
        tooLarge: 0,
        overLimit: 0,
      ));
      await c.close();
    });

    test('huỷ chọn → không thêm gì', () async {
      when(() => picker.pickFromLibrary(limit: any(named: 'limit')))
          .thenAnswer((_) async => const Ok(<PickedMedia>[]));
      final c = build()..open('inc');

      expect((await c.pickFromLibrary()).valueOrNull, (
        added: 0,
        tooLarge: 0,
        overLimit: 0,
      ));
      verifyNever(
        () => evidence.addFile(
          incidentId: any(named: 'incidentId'),
          sourcePath: any(named: 'sourcePath'),
          kind: any(named: 'kind'),
        ),
      );
      await c.close();
    });

    test('thư viện lỗi → Err, mở khoá nút', () async {
      when(() => picker.pickFromLibrary(limit: any(named: 'limit'))).thenAnswer(
        (_) async => const Err(NativeFailure('photo_access_denied')),
      );
      final c = build()..open('inc');

      expect(await c.pickFromLibrary(), isA<Err<Object>>());
      expect(c.state.capturing, isFalse);
      await c.close();
    });

    test('thêm file lỗi → dừng, trả Err', () async {
      when(
        () => evidence.addFile(
          incidentId: any(named: 'incidentId'),
          sourcePath: any(named: 'sourcePath'),
          kind: any(named: 'kind'),
        ),
      ).thenAnswer((_) async => const Err(StorageFailure('disk')));
      when(() => picker.pickFromLibrary(limit: any(named: 'limit'))).thenAnswer(
        (_) async => const Ok([
          PickedMedia(path: '/a.jpg', isVideo: false, bytes: mb),
          PickedMedia(path: '/b.jpg', isVideo: false, bytes: mb),
        ]),
      );
      final c = build()..open('inc');

      expect(await c.pickFromLibrary(), isA<Err<Object>>());
      verify(
        () => evidence.addFile(
          incidentId: any(named: 'incidentId'),
          sourcePath: any(named: 'sourcePath'),
          kind: any(named: 'kind'),
        ),
      ).called(1);
      await c.close();
    });
  });

  group('ghi chú', () {
    test('chỉ lưu khi saveNote (mất focus), không theo từng phím', () async {
      final c = build()
        ..open('inc')
        ..draftNote = 'p'
        ..draftNote = 'phanh gấp ';
      verifyNever(() => evidence.updateNote(any(), any()));

      await c.saveNote();
      verify(() => evidence.updateNote('inc', 'phanh gấp')).called(1);

      await c.saveNote(); // không đổi gì → không lưu lại
      verifyNever(() => evidence.updateNote(any(), any()));
      await c.close();
    });

    test('rời màn khi chưa lưu → lưu trong close()', () async {
      final c = build()
        ..open('inc')
        ..draftNote = 'ghi chú';

      await c.close();

      verify(() => evidence.updateNote('inc', 'ghi chú')).called(1);
    });
  });

  group('UploadIndicatorCubit', () {
    IncidentUpload inc(String id, {int active = 1, int errors = 0}) =>
        IncidentUpload(
          incidentId: id,
          type: IncidentType.other,
          occurredAt: _t0,
          activeCount: active,
          errorCount: errors,
        );
    UploadSummary uploading(List<IncidentUpload> incidents) => UploadSummary(
      activeCount: incidents.fold(0, (s, i) => s + i.activeCount),
      errorCount: incidents.fold(0, (s, i) => s + i.errorCount),
      latestIncidentId: incidents.first.incidentId,
      incidents: incidents,
    );
    late StreamController<UploadSummary> summaries;

    /// File còn trên máy theo sự cố khi nó rời khỏi tổng; mặc định 1 file
    /// (= tải xong).
    late Map<String, int> remaining;

    setUp(() {
      summaries = StreamController();
      remaining = {};
      when(() => evidence.watchSummary()).thenAnswer((_) => summaries.stream);
      when(() => evidence.watchEvidence(any())).thenAnswer((inv) {
        final id = inv.positionalArguments.first as String;
        return Stream.value([
          for (var k = 0; k < (remaining[id] ?? 1); k++)
            _file('$id-$k', EvidenceState.verified),
        ]);
      });
    });
    tearDown(() => summaries.close());

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'tải → hết → "xong" liệt kê mọi sự cố đã tải, giữ tới khi hide',
      build: () => UploadIndicatorCubit(evidence),
      act: (c) async {
        summaries
          ..add(uploading([inc('b'), inc('a')]))
          // b xong trước: a vẫn được nhớ, b vẫn trong danh sách "xong".
          ..add(uploading([inc('a')]))
          ..add(const UploadSummary())
          ..add(const UploadSummary());
        await pumpEventQueue();
        c.hide();
      },
      expect: () => [
        isA<UploadIndicatorActive>(),
        // b xong trước vẫn giữ chỗ trong sheet (đã xong), không biến mất.
        isA<UploadIndicatorActive>().having(
          (s) => [
            for (final i in s.incidents)
              (i.incidentId, i.upload.activeCount, i.status),
          ],
          'incidents',
          [
            ('b', 0, UploadRowStatus.uploaded),
            ('a', 1, UploadRowStatus.inProgress),
          ],
        ),
        isA<UploadIndicatorDone>().having(
          (s) => s.incidents.map((i) => i.incidentId),
          'incidents',
          ['b', 'a'],
        ),
        isA<UploadIndicatorHidden>(),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      '% cả đợt: sự cố xong trước tính đủ, không tụt',
      build: () => UploadIndicatorCubit(evidence),
      act: (_) async {
        IncidentUpload bytes(String id, int up, int total) =>
            inc(id).copyWith(uploadedBytes: up, totalBytes: total);
        summaries
          ..add(uploading([bytes('b', 90, 100), bytes('a', 10, 100)]))
          // b xong: summary chỉ còn a (10/100) nhưng đợt là 110/200.
          ..add(uploading([bytes('a', 10, 100)]));
        await pumpEventQueue();
      },
      expect: () => [
        isA<UploadIndicatorActive>().having((s) => s.progress, 'p', 0.5),
        isA<UploadIndicatorActive>().having((s) => s.progress, 'p', 0.55),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'sự cố chỉ có file lỗi (chưa tải trong đợt) vẫn nằm trong sheet',
      build: () => UploadIndicatorCubit(evidence),
      act: (_) async {
        summaries.add(uploading([inc('a'), inc('e', active: 0, errors: 1)]));
        await pumpEventQueue();
      },
      expect: () => [
        isA<UploadIndicatorActive>().having(
          (s) => s.incidents.map((i) => i.incidentId),
          'incidents',
          ['a', 'e'],
        ),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'chỉ có file lỗi rồi hết → ẩn luôn, không báo "xong"',
      build: () => UploadIndicatorCubit(evidence),
      act: (c) async {
        summaries
          ..add(uploading([inc('a', active: 0, errors: 1)]))
          ..add(const UploadSummary());
        await pumpEventQueue();
      },
      expect: () => [
        isA<UploadIndicatorActive>(),
        isA<UploadIndicatorHidden>(),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'đang "xong" mà có file mới tải → hiện tiến độ lại; xong → gồm cả hai',
      build: () => UploadIndicatorCubit(evidence),
      act: (c) async {
        summaries
          ..add(uploading([inc('a')]))
          ..add(const UploadSummary())
          ..add(uploading([inc('b')]))
          ..add(const UploadSummary());
        await pumpEventQueue();
      },
      expect: () => [
        isA<UploadIndicatorActive>(),
        isA<UploadIndicatorDone>(),
        isA<UploadIndicatorActive>(),
        isA<UploadIndicatorDone>().having(
          (s) => s.incidents.map((i) => i.incidentId),
          'incidents',
          ['b', 'a'],
        ),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'xoá hết file của một sự cố giữa lúc tải → dòng "đã xoá", không tính %',
      build: () => UploadIndicatorCubit(evidence),
      act: (_) async {
        remaining['b'] = 0;
        IncidentUpload bytes(String id, int up, int total) =>
            inc(id).copyWith(uploadedBytes: up, totalBytes: total);
        summaries
          ..add(uploading([bytes('b', 50, 100), bytes('a', 10, 100)]))
          ..add(uploading([bytes('a', 10, 100)]))
          ..add(const UploadSummary());
        await pumpEventQueue();
      },
      expect: () => [
        isA<UploadIndicatorActive>(),
        isA<UploadIndicatorActive>()
            .having(
              (s) => [for (final i in s.incidents) (i.incidentId, i.status)],
              'incidents',
              [
                ('b', UploadRowStatus.removed),
                ('a', UploadRowStatus.inProgress),
              ],
            )
            .having((s) => s.progress, 'chỉ tính a', 0.1),
        isA<UploadIndicatorDone>().having(
          (s) => [for (final i in s.incidents) (i.incidentId, i.status)],
          'incidents',
          [('b', UploadRowStatus.removed), ('a', UploadRowStatus.uploaded)],
        ),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'xoá 1 trong 2 file rồi file kia tải xong → "xong" kèm số file đã xoá',
      build: () => UploadIndicatorCubit(evidence),
      act: (_) async {
        summaries
          ..add(uploading([inc('a', active: 2)]))
          ..add(uploading([inc('a')])) // một file bị xoá: 2 → 1
          ..add(const UploadSummary());
        await pumpEventQueue();
      },
      expect: () => [
        isA<UploadIndicatorActive>(),
        isA<UploadIndicatorActive>().having(
          (s) => s.incidents.single.deletedCount,
          'deleted',
          1,
        ),
        isA<UploadIndicatorDone>().having(
          (s) => (s.incidents.single.status, s.incidents.single.deletedCount),
          'a',
          (UploadRowStatus.uploaded, 1),
        ),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'file tải xong giữa đợt (sang doneCount) không bị tính là xoá',
      build: () => UploadIndicatorCubit(evidence),
      act: (_) async {
        remaining['a'] = 2; // cả hai file đã tải xong, còn trên máy
        summaries
          ..add(uploading([inc('a', active: 2)]))
          ..add(uploading([inc('a').copyWith(doneCount: 1)]))
          ..add(const UploadSummary());
        await pumpEventQueue();
      },
      skip: 2,
      expect: () => [
        isA<UploadIndicatorDone>().having(
          (s) => s.incidents.single.deletedCount,
          'deleted',
          0,
        ),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'xoá hết mọi file đang tải → ẩn, không báo "xong"',
      build: () => UploadIndicatorCubit(evidence),
      act: (_) async {
        remaining['a'] = 0;
        summaries
          ..add(uploading([inc('a')]))
          ..add(const UploadSummary());
        await pumpEventQueue();
      },
      expect: () => [
        isA<UploadIndicatorActive>(),
        isA<UploadIndicatorHidden>(),
      ],
    );

    blocTest<UploadIndicatorCubit, UploadIndicatorState>(
      'chạm dòng đã xong → bỏ dòng; hết dòng → ẩn nút; dòng đang tải không bỏ',
      build: () => UploadIndicatorCubit(evidence),
      act: (c) async {
        summaries
          ..add(uploading([inc('b'), inc('a')]))
          ..add(uploading([inc('a')]));
        await pumpEventQueue();
        c
          ..dismiss('a') // đang tải → không đổi
          ..dismiss('b');
        summaries.add(const UploadSummary());
        await pumpEventQueue();
        c.dismiss('a');
      },
      skip: 2,
      expect: () => [
        isA<UploadIndicatorActive>().having(
          (s) => s.incidents.map((i) => i.incidentId),
          'b đã bỏ',
          ['a'],
        ),
        isA<UploadIndicatorDone>().having(
          (s) => s.incidents.map((i) => i.incidentId),
          'incidents',
          ['a'],
        ),
        isA<UploadIndicatorHidden>(),
      ],
    );

    test('không có gì tải → ẩn; hide khi không "xong" không đổi gì', () async {
      final c = UploadIndicatorCubit(evidence);
      summaries.add(const UploadSummary());
      await pumpEventQueue();
      c.hide();
      expect(c.state, isA<UploadIndicatorHidden>());
      await c.close();
    });
  });

  group('giới hạn 1 video, 3 ảnh', () {
    const mb = 1 << 20;
    void stubAdd() => when(
      () => evidence.addFile(
        incidentId: any(named: 'incidentId'),
        sourcePath: any(named: 'sourcePath'),
        kind: any(named: 'kind'),
      ),
    ).thenAnswer((_) async => Ok(_file('x', EvidenceState.hashing)));

    test('chọn quá → chỉ thêm đủ giới hạn mỗi loại, đếm phần thừa', () async {
      stubAdd();
      when(() => picker.pickFromLibrary(limit: any(named: 'limit'))).thenAnswer(
        (_) async => const Ok([
          PickedMedia(path: '/v1.mp4', isVideo: true, bytes: mb),
          PickedMedia(path: '/v2.mp4', isVideo: true, bytes: mb),
          PickedMedia(path: '/p1.jpg', isVideo: false, bytes: mb),
          PickedMedia(path: '/p2.jpg', isVideo: false, bytes: mb),
          PickedMedia(path: '/p3.jpg', isVideo: false, bytes: mb),
          PickedMedia(path: '/p4.jpg', isVideo: false, bytes: mb),
        ]),
      );
      final c = build()..open('inc');

      expect((await c.pickFromLibrary()).valueOrNull, (
        added: 4,
        tooLarge: 0,
        overLimit: 2,
      ));
      verify(() => picker.pickFromLibrary(limit: 4)).called(1);
      verifyNever(
        () => evidence.addFile(
          incidentId: any(named: 'incidentId'),
          sourcePath: '/v2.mp4',
          kind: any(named: 'kind'),
        ),
      );
      await c.close();
    });

    test(
      'đã đủ 3 ảnh → chụp ảnh không mở camera; thư viện chỉ còn 1',
      () async {
        stubAdd();
        when(() => picker.pickFromLibrary(limit: any(named: 'limit')))
            .thenAnswer((_) async => const Ok(<PickedMedia>[]));
        final c = build()..open('inc');
        files.add([
          for (final id in ['a', 'b', 'c']) _file(id, EvidenceState.hashed),
        ]);
        await pumpEventQueue();

        expect(c.state.canAdd(EvidenceKind.photo), isFalse);
        expect(c.state.remaining(EvidenceKind.video), 1);
        expect(await c.capture(EvidenceKind.photo), const Ok<Evidence?>(null));
        verifyNever(() => picker.takePhoto());

        await c.pickFromLibrary();
        verify(() => picker.pickFromLibrary(limit: 1)).called(1);
        await c.close();
      },
    );

    test('đủ cả hai loại → không mở thư viện', () async {
      final c = build()..open('inc');
      files.add([
        for (final id in ['a', 'b', 'c']) _file(id, EvidenceState.hashed),
        _file('v', EvidenceState.hashed, kind: EvidenceKind.video),
      ]);
      await pumpEventQueue();

      expect(c.state.canAddAny, isFalse);
      expect((await c.pickFromLibrary()).valueOrNull, (
        added: 0,
        tooLarge: 0,
        overLimit: 0,
      ));
      verifyNever(() => picker.pickFromLibrary(limit: any(named: 'limit')));
      await c.close();
    });
  });

  group('gửi sự cố', () {
    test('chưa có file → không gửi', () async {
      final c = build()..open('inc');
      await pumpEventQueue();

      expect(c.state.canSubmit, isFalse);
      expect(await c.submit(), const Ok(unit));
      verifyNever(() => evidence.submit(any()));
      await c.close();
    });

    test('lưu ghi chú đang gõ rồi gửi', () async {
      when(() => evidence.submit('inc'))
          .thenAnswer((_) async => const Ok(unit));
      final c = build()..open('inc');
      files.add([_file('a', EvidenceState.hashed)]);
      await pumpEventQueue();
      c.draftNote = ' kẹt xe ';

      expect(await c.submit(), const Ok(unit));
      verifyInOrder([
        () => evidence.updateNote('inc', 'kẹt xe'),
        () => evidence.submit('inc'),
      ]);
      await c.close();
    });

    test('đã gửi + tải xong hết → hỏi server đúng một lần', () async {
      when(() => evidence.watchIncident(any())).thenAnswer(
        (_) => Stream.value(
          Incident(
            id: 'inc',
            type: IncidentType.other,
            occurredAt: _t0,
            submittedAt: _t0,
          ),
        ),
      );
      when(() => evidence.refreshFromServer('inc'))
          .thenAnswer((_) async => const Ok(unit));
      final c = build()..open('inc');
      files.add([_file('a', EvidenceState.uploading)]);
      await pumpEventQueue();
      verifyNever(() => evidence.refreshFromServer(any()));

      files.add([_file('a', EvidenceState.verified)]);
      await pumpEventQueue();
      files.add([_file('a', EvidenceState.verified)]);
      await pumpEventQueue();

      expect(c.state.allUploaded, isTrue);
      verify(() => evidence.refreshFromServer('inc')).called(1);
      await c.close();
    });
  });
}
