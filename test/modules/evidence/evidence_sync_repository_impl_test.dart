import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/evidence/data/models/evidence_upload_dto.dart';
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_signals.dart';
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_sync_repository_impl.dart';
import 'package:fleet_companion/modules/evidence/data/sources/remote/uploads_remote_source.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_current_user.dart';

class _MockClient extends Mock implements UploadsRemoteSource;

DioException _status(int code) => DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.badResponse,
  response: Response<void>(requestOptions: RequestOptions(), statusCode: code),
);

void main() {
  late Directory root;
  late AppDatabase db;
  late _MockClient client;
  late EvidenceSignals signals;
  late EvidenceSyncRepositoryImpl repo;
  late FakeCurrentUser user;

  /// File thử 2500 byte, chunk 1000.
  final bytes = Uint8List.fromList([for (var i = 0; i < 2500; i++) i % 251]);
  final hash = '${sha256.convert(bytes)}';

  setUpAll(() {
    registerFallbackValue(
      const CreateUploadDto(
        incidentId: '',
        fileName: '',
        size: 0,
        sha256: '',
        mime: '',
      ),
    );
    registerFallbackValue(Uint8List(0));
  });

  setUp(() async {
    root = await Directory.systemTemp.createTemp('evidence_sync');
    db = AppDatabase(NativeDatabase.memory());
    client = _MockClient();
    signals = EvidenceSignals();
    user = FakeCurrentUser();
    repo = EvidenceSyncRepositoryImpl.withOptions(
      db,
      client,
      signals,
      user,
      root: () async => root,
    );
    await File('${root.path}/inc/e1.mp4').create(recursive: true);
    await File('${root.path}/inc/e1.mp4').writeAsBytes(bytes);
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  Future<void> insert({
    String state = 'hashed',
    String? sha = 'use-hash',
    String? uploadId,
    int uploaded = 0,
    int? size,
  }) async {
    // File luôn thuộc một sự cố; test không tự tạo → sự cố đã gửi của 'u1'.
    await db
        .into(db.incidents)
        .insert(
          IncidentsCompanion.insert(
            id: 'inc',
            type: 'dtc',
            occurredAtMs: 0,
            submittedAtMs: const Value(1),
            ownerId: const Value('u1'),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    await db
        .into(db.evidenceItems)
        .insert(
          EvidenceItemsCompanion.insert(
            id: 'e1',
            incidentId: 'inc',
            path: 'inc/e1.mp4',
            fileName: 'e1.mp4',
            mime: 'video/mp4',
            sizeBytes: size ?? bytes.length,
            sha256: Value(sha == 'use-hash' ? hash : sha),
            state: state,
            uploadId: Value(uploadId),
            uploadedBytes: Value(uploaded),
            chunkSize: const Value(1000),
            createdAtMs: 0,
          ),
        );
  }

  /// Sự cố 'inc'; [submitted] = đã bấm "Gửi sự cố".
  Future<void> incident({
    int meta = 1,
    int synced = 0,
    bool submitted = true,
    String? owner = 'u1',
  }) => db
      .into(db.incidents)
      .insert(
        IncidentsCompanion.insert(
          id: 'inc',
          type: 'dtc',
          occurredAtMs: 0,
          metaVersion: Value(meta),
          syncedMetaVersion: Value(synced),
          submittedAtMs: Value(submitted ? 1 : null),
          ownerId: Value(owner),
        ),
      );

  Future<EvidenceRow> row() => (db.select(
    db.evidenceItems,
  )..where((e) => e.id.equals('e1'))).getSingle();

  void serverAccepts() {
    when(() => client.create(any())).thenAnswer(
      (_) async => const UploadSessionDto(
        uploadId: 'u1',
        offset: 0,
        chunkSize: 1000,
        state: 'uploading',
      ),
    );
    when(() => client.patch('u1', any(), any())).thenAnswer(
      (inv) async =>
          (inv.positionalArguments[1] as int) +
          (inv.positionalArguments[2] as Uint8List).length,
    );
    when(() => client.complete('u1')).thenAnswer((_) async {});
  }

  test(
    'tạo phiên → 3 chunk → complete → verified; chunk đúng nội dung',
    () async {
      await insert();
      serverAccepts();

      final results = <bool>[];
      while (true) {
        final r = await repo.uploadStep('e1');
        results.add(r.valueOrNull!);
        if (!r.valueOrNull!) break;
      }

      expect(results, [true, true, true, true, false]);
      expect((await row()).state, 'verified');
      final sent = verify(() => client.patch('u1', captureAny(), captureAny()))
          .captured;
      expect(sent[0], 0);
      expect(sent[2], 1000);
      expect(sent[4], 2000);
      expect((sent[5] as Uint8List).length, 500);
      expect(sent[1], bytes.sublist(0, 1000));
    },
  );

  test('409 khi PATCH → HEAD → lưu offset server, không trả Err', () async {
    await insert(state: 'uploading', uploadId: 'u1');
    when(() => client.patch('u1', 0, any()))
        .thenAnswer((_) async => throw _status(409));
    when(() => client.head('u1')).thenAnswer((_) async => 1000);

    final r = await repo.uploadStep('e1');

    expect(r, const Ok(true));
    expect((await row()).uploadedBytes, 1000);
  });

  test('404 (server mất phiên / hết hạn) → bỏ phiên, tạo lại từ 0', () async {
    await insert(state: 'uploading', uploadId: 'u1', uploaded: 1000);
    when(() => client.patch('u1', 1000, any()))
        .thenAnswer((_) async => throw _status(404));

    expect(await repo.uploadStep('e1'), const Ok(true));
    final r = await row();
    expect(r.uploadId, isNull);
    expect(r.uploadedBytes, 0);
    expect(r.state, 'hashed');
  });

  test('422 khi complete → mismatch, hết việc', () async {
    await insert(state: 'uploading', uploadId: 'u1', uploaded: 2500);
    when(() => client.complete('u1'))
        .thenAnswer((_) async => throw _status(422));

    expect(await repo.uploadStep('e1'), const Ok(false));
    expect((await row()).state, 'mismatch');
  });

  test('lỗi mạng → Err, giữ nguyên tiến độ', () async {
    await insert(state: 'uploading', uploadId: 'u1', uploaded: 1000);
    when(() => client.patch('u1', 1000, any())).thenAnswer(
      (_) async => throw DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    );

    expect(await repo.uploadStep('e1'), isA<Err<bool>>());
    expect((await row()).uploadedBytes, 1000);
  });

  test('file mất → missingFile, không gọi server', () async {
    await insert();
    await File('${root.path}/inc/e1.mp4').delete();

    expect(await repo.uploadStep('e1'), const Ok(false));
    expect((await row()).state, 'missingFile');
    verifyZeroInteractions(client);
  });

  test('file đổi kích thước sau khi hash → mismatch, không PATCH', () async {
    await insert(state: 'uploading', uploadId: 'u1', size: 3000);

    expect(await repo.uploadStep('e1'), const Ok(false));
    expect((await row()).state, 'mismatch');
    verifyNever(() => client.patch(any(), any(), any()));
  });

  test('sha256 null (app chết khi hash) → bước riêng tính lại', () async {
    await insert(state: 'hashing', sha: null);

    expect(await repo.uploadStep('e1'), const Ok(true));
    final r = await row();
    expect(r.sha256, hash);
    expect(r.state, 'hashed');
  });

  test('đang hash ở nền → bỏ qua (không hash trùng)', () async {
    await incident();
    await insert(state: 'hashing', sha: null);
    expect((await repo.pendingEvidence()).valueOrNull, ['e1']);
    signals.hashing.add('e1');

    expect((await repo.pendingEvidence()).valueOrNull, isEmpty);
    expect(await repo.uploadStep('e1'), const Ok(false));
  });

  test('sự cố nháp: không gửi sự cố, không tải file', () async {
    await incident(submitted: false);
    await insert();

    expect((await repo.pendingIncidents()).valueOrNull, isEmpty);
    expect((await repo.pendingEvidence()).valueOrNull, isEmpty);
  });

  group('sự cố', () {
    setUpAll(() {
      registerFallbackValue(
        IncidentUploadDto(type: '', occurredAt: DateTime(2026)),
      );
    });

    test('chưa gửi → pending; PUT xong → hết pending', () async {
      await incident();
      when(() => client.putIncident('inc', any())).thenAnswer((_) async {});

      expect((await repo.pendingIncidents()).valueOrNull, ['inc']);
      expect(await repo.uploadIncident('inc'), const Ok(false));
      expect((await repo.pendingIncidents()).valueOrNull, isEmpty);
    });
  });

  group('chủ dữ liệu', () {
    setUpAll(() {
      registerFallbackValue(
        IncidentUploadDto(type: '', occurredAt: DateTime(2026)),
      );
    });

    /// Sự cố [id] của [owner] + một file ở [state].
    Future<void> owned(
      String id,
      String? owner, {
      String state = 'hashed',
      bool submitted = true,
      int meta = 1,
      int synced = 1,
    }) async {
      await db
          .into(db.incidents)
          .insert(
            IncidentsCompanion.insert(
              id: id,
              type: 'dtc',
              occurredAtMs: 0,
              metaVersion: Value(meta),
              syncedMetaVersion: Value(synced),
              submittedAtMs: Value(submitted ? 1 : null),
              ownerId: Value(owner),
            ),
          );
      final file = File('${root.path}/$id/f-$id.jpg');
      await file.create(recursive: true);
      await file.writeAsBytes([1, 2, 3]);
      await db
          .into(db.evidenceItems)
          .insert(
            EvidenceItemsCompanion.insert(
              id: 'f-$id',
              incidentId: id,
              path: '$id/f-$id.jpg',
              fileName: 'f.jpg',
              mime: 'image/jpeg',
              sizeBytes: 3,
              sha256: const Value('x'),
              state: state,
              createdAtMs: 0,
            ),
          );
    }

    test('pending chỉ gồm sự cố / file của người đang đăng nhập', () async {
      await owned('mine', 'u1', synced: 0);
      await owned('other', 'u2', synced: 0);
      await owned('none', null, synced: 0);

      expect((await repo.pendingIncidents()).valueOrNull, ['mine']);
      expect((await repo.pendingEvidence()).valueOrNull, ['f-mine']);

      user.id = null;
      expect((await repo.pendingIncidents()).valueOrNull, isEmpty);
      expect((await repo.pendingEvidence()).valueOrNull, isEmpty);
    });

    test(
      'không gửi sự cố / file của người khác (đổi tài khoản giữa vòng)',
      () async {
        await owned('other', 'u2', synced: 0);

        expect((await repo.uploadIncident('other')).valueOrNull, isFalse);
        expect((await repo.uploadStep('f-other')).valueOrNull, isFalse);
        verifyNever(() => client.putIncident(any(), any()));
        verifyNever(() => client.create(any()));
      },
    );

    test('claimUnowned gán chủ cho sự cố chưa có chủ (cả nháp)', () async {
      await owned('none', null);
      await owned('draft', null, submitted: false);
      await owned('other', 'u2');

      expect((await repo.claimUnowned('u1')).valueOrNull, 2);
      final owners = {
        for (final r in await db.select(db.incidents).get()) r.id: r.ownerId,
      };
      expect(owners, {'none': 'u1', 'draft': 'u1', 'other': 'u2'});
    });

    test('pendingCountByOwner: thông tin chưa gửi hoặc còn file; bỏ nháp / xong / chưa có chủ', () async {
      await owned('a-meta', 'u1', state: 'verified', synced: 0);
      await owned('a-file', 'u1', state: 'uploading');
      await owned('a-done', 'u1', state: 'verified');
      await owned('a-draft', 'u1', submitted: false, synced: 0);
      await owned('b-file', 'u2');
      await owned('none', null, synced: 0);

      expect((await repo.pendingCountByOwner()).valueOrNull, {
        'u1': 2,
        'u2': 1,
      });
    });

    test('discardPending xoá sự cố chưa xong + file trên máy, giữ nháp và sự cố đã xong', () async {
      await owned('b-file', 'u2', state: 'uploading');
      await owned('b-done', 'u2', state: 'verified');
      await owned('b-draft', 'u2', submitted: false, synced: 0);
      await owned('a-file', 'u1');
      var notified = 0;
      final sub = signals.changes.listen((_) => notified++);
      addTearDown(sub.cancel);

      expect((await repo.discardPending('u2')).valueOrNull, 1);
      await pumpEventQueue();

      final left = {for (final r in await db.select(db.incidents).get()) r.id};
      expect(left, {'b-done', 'b-draft', 'a-file'});
      expect(
        (await db.select(db.evidenceItems).get()).map((e) => e.id),
        isNot(contains('f-b-file')),
      );
      expect(File('${root.path}/b-file/f-b-file.jpg').existsSync(), isFalse);
      expect(File('${root.path}/b-draft/f-b-draft.jpg').existsSync(), isTrue);
      expect(notified, 1);
    });
  });
}
