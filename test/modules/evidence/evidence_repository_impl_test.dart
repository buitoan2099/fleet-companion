import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/evidence/data/models/evidence_upload_dto.dart';
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_repository_impl.dart';
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_signals.dart';
import 'package:fleet_companion/modules/evidence/data/sources/local/evidence_files.dart';
import 'package:fleet_companion/modules/evidence/data/sources/local/video_thumbnailer.dart';
import 'package:fleet_companion/modules/evidence/data/sources/remote/uploads_remote_source.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_current_user.dart';
import '../../helpers/mp4_boxes.dart' as mp4;

class _MockThumbnailer extends Mock implements VideoThumbnailer;

class _MockClient extends Mock implements UploadsRemoteSource;

DioException _status(int code) => DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.badResponse,
  response: Response<void>(requestOptions: RequestOptions(), statusCode: code),
);

void main() {
  late Directory root;
  late Directory picked;
  late AppDatabase db;
  late EvidenceSignals signals;
  late EvidenceRepositoryImpl repo;
  late FakeCurrentUser user;
  late _MockThumbnailer thumbnailer;
  late _MockClient client;
  var ids = 0;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('evidence_root');
    picked = await Directory.systemTemp.createTemp('picker');
    db = AppDatabase(NativeDatabase.memory());
    signals = EvidenceSignals();
    ids = 0;
    thumbnailer = _MockThumbnailer();
    // Giả native: ghi một JPEG giả ra đường dẫn được yêu cầu.
    when(
      () => thumbnailer.write(
        video: any(named: 'video'),
        jpeg: any(named: 'jpeg'),
      ),
    ).thenAnswer((inv) async {
      await File(inv.namedArguments[#jpeg] as String).writeAsBytes([0xFF]);
      return true;
    });
    client = _MockClient();
    user = FakeCurrentUser();
    repo = EvidenceRepositoryImpl.withOptions(
      db,
      signals,
      client,
      user,
      thumbnailer: thumbnailer,
      root: () async => root,
      now: () => DateTime.utc(2026, 12, 10, 9).add(Duration(seconds: ids)),
      newId: () => 'id${++ids}',
    );
  });

  tearDown(() async {
    await repo.idle();
    await db.close();
    await root.delete(recursive: true);
    await picked.delete(recursive: true);
  });

  Future<String> pick(String name, List<int> bytes) async {
    final f = File('${picked.path}/$name');
    await f.writeAsBytes(bytes);
    return f.path;
  }

  test(
    'addFile: copy vào <incident>/<id><ext>, xoá file tạm, hash ở nền',
    () async {
      final source = await pick('IMG_1.JPG', [1, 2, 3]);

      final added = (await repo.addFile(
        incidentId: 'inc',
        sourcePath: source,
        kind: EvidenceKind.photo,
      )).valueOrNull!;

      expect(added.state, EvidenceState.hashing);
      expect(added.localPath, '${root.path}/inc/id1.jpg');
      expect(await File(added.localPath!).readAsBytes(), [1, 2, 3]);

      await repo.idle();
      await pumpEventQueue();
      expect(File(source).existsSync(), isFalse);
      final row = await db.select(db.evidenceItems).getSingle();
      expect(row.path, 'inc/id1.jpg', reason: 'lưu đường dẫn tương đối');
      expect(row.mime, 'image/jpeg');
      expect(row.state, 'hashed');
      expect(row.sha256, '${sha256.convert([1, 2, 3])}');
      expect(signals.hashing, isEmpty);
    },
  );

  group('video', () {
    List<int> mp4Of(Duration d) => [
      ...mp4.box('ftyp', 'isom'.codeUnits),
      ...mp4.box('mdat', List.filled(64, 1)),
      ...mp4.box('moov', mp4.mvhdV0(timescale: 1000, units: d.inMilliseconds)),
    ];

    test('addFile: lưu thời lượng + tạo ảnh thu nhỏ trong .thumbs/', () async {
      final added = (await repo.addFile(
        incidentId: 'inc',
        sourcePath: await pick('clip.mp4', mp4Of(const Duration(seconds: 42))),
        kind: EvidenceKind.video,
      )).valueOrNull!;

      expect(added.duration, const Duration(seconds: 42));
      expect(added.thumbnailPath, '${root.path}/.thumbs/inc/id1.jpg');
      expect(File(added.thumbnailPath!).existsSync(), isTrue);
      verify(
        () => thumbnailer.write(
          video: '${root.path}/inc/id1.mp4',
          jpeg: '${root.path}/.thumbs/inc/id1.jpg',
        ),
      ).called(1);
    });

    test('tạo ảnh lỗi / thời lượng không đọc được → vẫn thêm file', () async {
      when(
        () => thumbnailer.write(
          video: any(named: 'video'),
          jpeg: any(named: 'jpeg'),
        ),
      ).thenAnswer((_) async => false);

      final added = (await repo.addFile(
        incidentId: 'inc',
        sourcePath: await pick('clip.webm', [1, 2, 3]),
        kind: EvidenceKind.video,
      )).valueOrNull!;

      expect(added.state, EvidenceState.hashing);
      expect(added.duration, isNull);
      expect(File(added.thumbnailPath!).existsSync(), isFalse);
    });

    test('ảnh chụp: không tạo ảnh thu nhỏ', () async {
      final added = (await repo.addFile(
        incidentId: 'inc',
        sourcePath: await pick('p.jpg', [1]),
        kind: EvidenceKind.photo,
      )).valueOrNull!;
      expect(added.thumbnailPath, isNull);
      verifyNever(
        () => thumbnailer.write(
          video: any(named: 'video'),
          jpeg: any(named: 'jpeg'),
        ),
      );
    });

    test('delete xoá cả ảnh thu nhỏ; cleanUpFiles giữ ảnh còn hàng, xoá ảnh mồ côi', () async {
      final keep = (await repo.addFile(
        incidentId: 'inc',
        sourcePath: await pick('a.mp4', mp4Of(const Duration(seconds: 1))),
        kind: EvidenceKind.video,
      )).valueOrNull!;
      final gone = (await repo.addFile(
        incidentId: 'inc',
        sourcePath: await pick('b.mp4', mp4Of(const Duration(seconds: 1))),
        kind: EvidenceKind.video,
      )).valueOrNull!;
      final orphan = File('${root.path}/.thumbs/inc/ghost.jpg')
        ..writeAsBytesSync([1]);
      await repo.idle();

      await repo.delete(gone.id);
      expect(File(gone.thumbnailPath!).existsSync(), isFalse);

      await repo.cleanUpFiles();
      expect(File(keep.thumbnailPath!).existsSync(), isTrue);
      expect(File(keep.localPath!).existsSync(), isTrue);
      expect(orphan.existsSync(), isFalse);
    });
  });

  /// Sự cố [id] ghi thẳng vào DB; [submitted] = đã bấm "Gửi sự cố".
  Future<void> incident(
    String id, {
    bool submitted = true,
    int at = 0,
    String? owner = 'u1',
  }) => db
      .into(db.incidents)
      .insert(
        IncidentsCompanion.insert(
          id: id,
          type: 'other',
          occurredAtMs: at,
          submittedAtMs: Value(submitted ? 1 : null),
          ownerId: Value(owner),
        ),
      );

  test(
    'watchIncidents: mới nhất trước, đếm file theo trạng thái, có nháp',
    () async {
      await incident('old', at: 1);
      await incident('new', at: 2);
      await incident('draft', submitted: false, at: 3);
      for (final name in ['a.jpg', 'b.jpg']) {
        await repo.addFile(
          incidentId: 'new',
          sourcePath: await pick(name, [1]),
          kind: EvidenceKind.photo,
        );
      }
      await repo.idle();
      await (db.update(db.evidenceItems)
            ..where((e) => e.fileName.equals('b.jpg')))
          .write(const EvidenceItemsCompanion(state: Value('mismatch')));

      final list = await repo.watchIncidents().first;
      expect(list.map((i) => i.incident.id), ['draft', 'new', 'old']);
      final latest = list[1];
      expect(latest.fileCount, 2);
      expect(latest.activeCount, 1);
      expect(latest.errorCount, 1);
      expect(list.first.isEmptyDraft, isTrue);
      expect(list.last.fileCount, 0);
      expect(list.last.isEmptyDraft, isFalse); // đã gửi → không phải nháp rỗng
    },
  );

  test('watchSummary: đếm file chưa xong + lỗi, sự cố mới nhất', () async {
    await incident('a');
    await incident('b');
    await repo.addFile(
      incidentId: 'a',
      sourcePath: await pick('v.mp4', List.filled(100, 1)),
      kind: EvidenceKind.video,
    );
    await repo.addFile(
      incidentId: 'b',
      sourcePath: await pick('p.jpg', List.filled(50, 2)),
      kind: EvidenceKind.photo,
    );
    await repo.idle();

    final s = await repo.watchSummary().first;
    expect(s.activeCount, 2);
    expect(s.totalBytes, 150);
    expect(s.latestIncidentId, 'b');
    expect(s.isVisible, isTrue);
  });

  test('watchSummary: bỏ file của sự cố nháp', () async {
    await incident('draft', submitted: false);
    await repo.addFile(
      incidentId: 'draft',
      sourcePath: await pick('p.jpg', [1]),
      kind: EvidenceKind.photo,
    );
    await repo.idle();

    final s = await repo.watchSummary().first;
    expect(s.activeCount, 0);
    expect(s.isVisible, isFalse);
  });

  group('chủ dữ liệu', () {
    test('createIncident gắn chủ là người đang đăng nhập', () async {
      final id = (await repo.createIncident(type: IncidentType.other))
          .valueOrNull!;
      final row = await (db.select(
        db.incidents,
      )..where((i) => i.id.equals(id))).getSingle();
      expect(row.ownerId, 'u1');
    });

    test('watchIncidents / watchSummary chỉ tính sự cố của mình', () async {
      await incident('mine');
      await incident('other', owner: 'u2');
      for (final id in ['mine', 'other']) {
        await repo.addFile(
          incidentId: id,
          sourcePath: await pick('$id.jpg', [1, 2]),
          kind: EvidenceKind.photo,
        );
      }
      await repo.idle();

      final list = await repo.watchIncidents().first;
      expect([for (final o in list) o.incident.id], ['mine']);
      final s = await repo.watchSummary().first;
      expect(s.activeCount, 1);
      expect(s.latestIncidentId, 'mine');

      user.id = null;
      expect(await repo.watchIncidents().first, isEmpty);
    });
  });

  group('nháp → gửi', () {
    Future<Evidence> addPhoto(String incidentId) async {
      final e = (await repo.addFile(
        incidentId: incidentId,
        sourcePath: await pick('p$ids.jpg', [ids]),
        kind: EvidenceKind.photo,
      )).valueOrNull!;
      await repo.idle();
      return e;
    }

    Future<void> setUploaded(String id, String uploadId) =>
        (db.update(db.evidenceItems)..where((e) => e.id.equals(id))).write(
          EvidenceItemsCompanion(
            state: const Value('verified'),
            uploadId: Value(uploadId),
            uploadedBytes: const Value(1),
          ),
        );

    Future<EvidenceRow?> rowOf(String id) => (db.select(
      db.evidenceItems,
    )..where((e) => e.id.equals(id))).getSingleOrNull();

    test(
      'watchEvidence: draft tới khi submit; submit chỉ ghi mốc một lần',
      () async {
        final id = (await repo.createIncident(type: IncidentType.other))
            .valueOrNull!;
        await addPhoto(id);
        expect((await repo.watchEvidence(id).first).single.draft, isTrue);

        final changes = <void>[];
        final sub = signals.changes.listen(changes.add);
        await repo.submit(id);
        await repo.submit(id);
        await pumpEventQueue();
        await sub.cancel();

        expect((await repo.watchEvidence(id).first).single.draft, isFalse);
        final row = await db.select(db.incidents).getSingle();
        expect(row.submittedAtMs, isNotNull);
        expect(changes, hasLength(1), reason: 'bấm lần hai không đổi gì');
        expect((await repo.watchIncident(id).first)!.submitted, isTrue);
      },
    );

    test('delete file nháp: chỉ xoá trên máy, không gọi server', () async {
      await incident('inc', submitted: false);
      final e = await addPhoto('inc');

      expect(await repo.delete(e.id), const Ok(unit));
      expect(await rowOf(e.id), isNull);
      expect(File(e.localPath!).existsSync(), isFalse);
      verifyZeroInteractions(client);
    });

    test('delete file đã gửi: xoá mềm trên server rồi xoá trên máy', () async {
      await incident('inc');
      final e = await addPhoto('inc');
      await setUploaded(e.id, 'u1');
      when(() => client.deleteEvidence('inc', 'u1')).thenAnswer((_) async {});

      expect(await repo.delete(e.id), const Ok(unit));
      verify(() => client.deleteEvidence('inc', 'u1')).called(1);
      expect(await rowOf(e.id), isNull);
      expect(File(e.localPath!).existsSync(), isFalse);
    });

    test('delete: server 404 → vẫn xoá; mất mạng → Err, giữ nguyên', () async {
      await incident('inc');
      final gone = await addPhoto('inc');
      final kept = await addPhoto('inc');
      await setUploaded(gone.id, 'u1');
      await setUploaded(kept.id, 'u2');
      when(() => client.deleteEvidence('inc', 'u1'))
          .thenAnswer((_) async => throw _status(404));
      when(() => client.deleteEvidence('inc', 'u2')).thenAnswer(
        (_) async => throw DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(await repo.delete(gone.id), const Ok(unit));
      expect(await rowOf(gone.id), isNull);

      expect((await repo.delete(kept.id)).isErr, isTrue);
      expect(await rowOf(kept.id), isNotNull);
      expect(File(kept.localPath!).existsSync(), isTrue);
    });

    test('delete file đã gửi mà chưa có phiên: chỉ xoá trên máy', () async {
      await incident('inc');
      final e = await addPhoto('inc');

      expect(await repo.delete(e.id), const Ok(unit));
      verifyZeroInteractions(client);
    });

    test('refreshFromServer: file server không còn → về hàng chờ', () async {
      await incident('inc');
      final kept = await addPhoto('inc');
      final lost = await addPhoto('inc');
      await setUploaded(kept.id, 'u1');
      await setUploaded(lost.id, 'u2');
      when(() => client.getIncident('inc')).thenAnswer(
        (_) async => const ServerIncidentDto(
          id: 'inc',
          evidence: [ServerEvidenceDto(uploadId: 'u1', sha256: 'x', size: 1)],
        ),
      );

      expect(await repo.refreshFromServer('inc'), const Ok(unit));
      expect((await rowOf(kept.id))!.state, 'verified');
      final r = (await rowOf(lost.id))!;
      expect(r.state, 'hashed');
      expect(r.uploadId, isNull);
      expect(r.uploadedBytes, 0);
    });

    test(
      'refreshFromServer: server không có sự cố (404) → gửi lại tất cả',
      () async {
        await incident('inc');
        await db.customUpdate('UPDATE incidents SET synced_meta_version = 1');
        final e = await addPhoto('inc');
        await setUploaded(e.id, 'u1');
        when(() => client.getIncident('inc'))
            .thenAnswer((_) async => throw _status(404));

        expect(await repo.refreshFromServer('inc'), const Ok(unit));
        expect((await rowOf(e.id))!.state, 'hashed');
        expect(
          (await db.select(db.incidents).getSingle()).syncedMetaVersion,
          0,
        );
      },
    );

    test('refreshFromServer: mất mạng → Err, không đổi gì', () async {
      await incident('inc');
      final e = await addPhoto('inc');
      await setUploaded(e.id, 'u1');
      when(() => client.getIncident('inc')).thenAnswer(
        (_) async => throw DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ),
      );

      expect((await repo.refreshFromServer('inc')).isErr, isTrue);
      expect((await rowOf(e.id))!.state, 'verified');
    });
  });

  test('summaryOf: verified không tính; lỗi tính riêng; gộp theo sự cố', () {
    IncidentRow inc(String id) => IncidentRow(
      id: id,
      type: 'dtc',
      note: '',
      occurredAtMs: 0,
      submittedAtMs: 1,
      metaVersion: 1,
      syncedMetaVersion: 0,
    );
    (EvidenceRow, IncidentRow) r(
      String state, {
      int size = 10,
      int up = 0,
      String? incident,
    }) => (
      EvidenceRow(
        id: state,
        incidentId: incident ?? 'i-$state',
        path: '',
        fileName: '',
        mime: '',
        sizeBytes: size,
        state: state,
        uploadedBytes: up,
        chunkSize: 1,
        createdAtMs: 0,
      ),
      inc(incident ?? 'i-$state'),
    );
    final s = EvidenceRepositoryImpl.summaryOf([
      r('missingFile'),
      r('uploading', up: 5),
      r('hashed', incident: 'i-uploading'),
      r('verified'),
    ]);
    expect(s.activeCount, 2);
    expect(s.errorCount, 1);
    expect(s.uploadedBytes, 5);
    expect(s.totalBytes, 20);
    expect(s.latestIncidentId, 'i-missingFile');
    expect(s.incidents.map((i) => i.incidentId), [
      'i-missingFile',
      'i-uploading',
    ]);
    final uploading = s.incidents[1];
    expect(uploading.activeCount, 2);
    expect(uploading.progress, 0.25);
    expect(uploading.type, IncidentType.dtc);
    expect(s.incidents.first.errorCount, 1);
  });

  test(
    'summaryOf: file xong của sự cố còn đang tải tính đủ byte, không đếm',
    () {
      const inc = IncidentRow(
        id: 'i',
        type: 'dtc',
        note: '',
        occurredAtMs: 0,
        submittedAtMs: 1,
        metaVersion: 1,
        syncedMetaVersion: 0,
      );
      const old = IncidentRow(
        id: 'old',
        type: 'dtc',
        note: '',
        occurredAtMs: 0,
        submittedAtMs: 1,
        metaVersion: 1,
        syncedMetaVersion: 0,
      );
      EvidenceRow row(String id, String state, int size, int up, String inc) =>
          EvidenceRow(
            id: id,
            incidentId: inc,
            path: '',
            fileName: '',
            mime: '',
            sizeBytes: size,
            state: state,
            uploadedBytes: up,
            chunkSize: 1,
            createdAtMs: 0,
          );
      final s = EvidenceRepositoryImpl.summaryOf([
        (row('a', 'verified', 60, 60, 'i'), inc),
        (row('b', 'uploading', 40, 10, 'i'), inc),
        // Sự cố cũ đã xong hết → không tính.
        (row('c', 'verified', 100, 100, 'old'), old),
      ]);
      expect(s.activeCount, 1);
      expect(s.totalBytes, 100);
      expect(s.uploadedBytes, 70);
      expect(s.incidents.map((i) => i.incidentId), ['i']);
      expect(s.incidents.single.activeCount, 1);
      expect(s.incidents.single.progress, 0.7);
    },
  );

  test('restart: bỏ phiên, hash lại; file mất → missingFile', () async {
    final added = (await repo.addFile(
      incidentId: 'inc',
      sourcePath: await pick('a.jpg', [9]),
      kind: EvidenceKind.photo,
    )).valueOrNull!;
    await repo.idle();
    await db
        .update(db.evidenceItems)
        .write(
          const EvidenceItemsCompanion(
            state: Value('mismatch'),
            uploadId: Value('u1'),
            uploadedBytes: Value(1),
          ),
        );

    await repo.restart(added.id);
    await repo.idle();
    var row = await db.select(db.evidenceItems).getSingle();
    expect(row.state, 'hashed');
    expect(row.uploadId, isNull);
    expect(row.uploadedBytes, 0);

    await File(added.localPath!).delete();
    await repo.restart(added.id);
    row = await db.select(db.evidenceItems).getSingle();
    expect(row.state, 'missingFile');
  });

  test('updateNote tăng metaVersion, ghi giống cũ thì không', () async {
    final id = (await repo.createIncident(type: IncidentType.dtc)).valueOrNull!;

    await repo.updateNote(id, 'phanh gấp ở ngã tư');
    await repo.updateNote(id, 'phanh gấp ở ngã tư');

    final row = await db.select(db.incidents).getSingle();
    expect(row.metaVersion, 2);
    expect(row.note, 'phanh gấp ở ngã tư');
  });

  test(
    'delete xoá hàng + file; cleanUpFiles dọn .tmp và file không hàng',
    () async {
      final added = (await repo.addFile(
        incidentId: 'inc',
        sourcePath: await pick('a.jpg', [1]),
        kind: EvidenceKind.photo,
      )).valueOrNull!;
      await repo.idle();
      final orphan = File('${root.path}/inc/old.jpg')..writeAsBytesSync([0]);
      final tmp = File('${root.path}/inc/x.jpg.tmp')..writeAsBytesSync([0]);

      await repo.cleanUpFiles();
      expect(orphan.existsSync(), isFalse);
      expect(tmp.existsSync(), isFalse);
      expect(File(added.localPath!).existsSync(), isTrue);

      await repo.delete(added.id);
      expect(File(added.localPath!).existsSync(), isFalse);
      expect(await db.select(db.evidenceItems).get(), isEmpty);
    },
  );

  test('sha256OfFile khớp crypto', () async {
    final path = await pick('h.bin', List.generate(70000, (i) => i % 256));
    expect(
      await sha256OfFile(path),
      '${sha256.convert(List.generate(70000, (i) => i % 256))}',
    );
  });
}
