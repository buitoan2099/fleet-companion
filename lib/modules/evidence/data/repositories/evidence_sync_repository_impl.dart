import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/evidence/data/mappers/evidence_row_mappers.dart';
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_signals.dart';
import 'package:fleet_companion/modules/evidence/data/sources/local/evidence_files.dart';
import 'package:fleet_companion/modules/evidence/data/sources/remote/uploads_remote_source.dart';
import 'package:fleet_companion/modules/evidence/domain/entities/evidence.dart';
import 'package:fleet_companion/modules/evidence/domain/repositories/evidence_sync_repository.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:fleet_companion/shared/session/contracts/current_user.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Gửi sự cố (`PUT /incidents`) và file bằng chứng (tải theo chunk, tiếp từ
/// offset) lên server. Mỗi [uploadStep] làm **một** việc rồi lưu tiến độ vào
/// Drift → app chết ở đâu thì bước sau làm tiếp đúng chỗ.
///
/// **Server giữ offset**: `uploadedBytes` chỉ là bản sao để hiện tiến độ và
/// gửi bước sau; lệch thì server trả 409 → `HEAD` lấy lại. 409 / 404 / 422 là
/// tình huống bình thường của giao thức nên xử lý ở đây, không trả `Err` (với
/// `SyncRepository`, 4xx = "gửi lại vô ích" → `failed`).
///
/// Chỉ gửi sự cố (và file của sự cố) do người đang đăng nhập tạo – xem
/// `ownerId` ở bảng `incidents`.
@LazySingleton(as: EvidenceSyncRepository)
class EvidenceSyncRepositoryImpl implements EvidenceSyncRepository {
  EvidenceSyncRepositoryImpl(
    AppDatabase db,
    UploadsRemoteSource client,
    EvidenceSignals signals,
    CurrentUser user,
  ) : this.withOptions(db, client, signals, user);

  @visibleForTesting
  EvidenceSyncRepositoryImpl.withOptions(
    this._db,
    this._client,
    this._signals,
    this._user, {
    Future<Directory> Function()? root,
  }) : _rootOf = root ?? evidenceRoot;

  final AppDatabase _db;
  final UploadsRemoteSource _client;
  final EvidenceSignals _signals;
  final CurrentUser _user;
  final Future<Directory> Function() _rootOf;

  /// Lấy một lần, dùng lại: đường dẫn trong DB là tương đối với thư mục này.
  late final Future<Directory> _root = _rootOf();

  /// Trạng thái cuối – không còn gì gửi. `mismatch` không tự thử lại (gửi lại
  /// vẫn sai hash), chờ người dùng bấm "Tải lại" (`EvidenceRepository.restart`).
  static final Set<String> _done = {
    EvidenceState.verified.name,
    EvidenceState.mismatch.name,
    EvidenceState.missingFile.name,
  };

  /// `SyncRepository` nghe để chạy lượt mới ngay khi có sự cố / file mới.
  @override
  Stream<void> get changes => _signals.changes;

  // ---------------------------------------------------------------------------
  // Sự cố
  // ---------------------------------------------------------------------------

  /// Còn chênh phiên bản = server chưa có bản mới nhất (mới tạo hoặc vừa sửa
  /// ghi chú). Dùng phiên bản thay cờ `synced` để không mất lần sửa giữa lúc gửi.
  @override
  Future<Result<List<String>>> pendingIncidents() => guardDatabase(() async {
    final owner = _user.id;
    if (owner == null) return const <String>[];
    // Nháp (chưa bấm "Gửi sự cố") chỉ nằm trên máy.
    final rows =
        await (_db.select(_db.incidents)..where(
              (i) =>
                  i.metaVersion.isBiggerThan(i.syncedMetaVersion) &
                  i.submittedAtMs.isNotNull() &
                  i.ownerId.equals(owner),
            ))
            .get();
    return [for (final r in rows) r.id];
  });

  /// `PUT` theo id do app tạo → gửi lại (mất phản hồi) chỉ ghi đè, không trùng.
  @override
  Future<Result<bool>> uploadIncident(String incidentId) async {
    final read = await guardDatabase(
      () => (_db.select(
        _db.incidents,
      )..where((i) => i.id.equals(incidentId))).getSingleOrNull(),
    );
    if (read case Err(:final failure)) return Err(failure);
    final row = read.valueOrNull;
    // Đã xoá, lượt khác đã gửi xong bản này, hoặc đổi tài khoản giữa vòng.
    if (row == null ||
        row.metaVersion <= row.syncedMetaVersion ||
        !_isMine(row.ownerId)) {
      return const Ok(false);
    }
    final sent = await guardApi(
      () => _client.putIncident(row.id, row.toUploadDto()),
    );
    if (sent case Err(:final failure)) return Err(failure);
    // Chỉ ghi phiên bản đã gửi: đổi ghi chú trong lúc gửi → còn chênh → gửi lại.
    return await guardDatabase(() async {
      await (_db.update(_db.incidents)..where(
            (i) =>
                i.id.equals(row.id) &
                i.syncedMetaVersion.isSmallerThanValue(row.metaVersion),
          ))
          .write(IncidentsCompanion(syncedMetaVersion: Value(row.metaVersion)));
      final now = await (_db.select(
        _db.incidents,
      )..where((i) => i.id.equals(row.id))).getSingle();
      // Đọc lại: true = có bản mới hơn trong lúc gửi → SyncRepository gọi tiếp.
      return now.metaVersion > now.syncedMetaVersion;
    });
  }

  // ---------------------------------------------------------------------------
  // File
  // ---------------------------------------------------------------------------

  /// File chưa ở trạng thái cuối, cũ trước. Bỏ file đang hash ở nền
  /// (`EvidenceRepositoryImpl`) để không hash trùng; `hashing` nằm trong RAM nên
  /// app chết → set rỗng → file còn `sha256 = null` được [uploadStep] hash lại.
  @override
  Future<Result<List<String>>> pendingEvidence() => guardDatabase(() async {
    final owner = _user.id;
    if (owner == null) return const <String>[];
    final e = _db.evidenceItems;
    final i = _db.incidents;
    // Chỉ file của sự cố đã gửi: nháp không tải.
    final rows =
        await (_db.select(e).join([innerJoin(i, i.id.equalsExp(e.incidentId))])
              ..where(
                e.state.isNotIn(_done) &
                    i.submittedAtMs.isNotNull() &
                    i.ownerId.equals(owner),
              )
              ..orderBy([OrderingTerm(expression: e.createdAtMs)]))
            .get();
    return [
      for (final r in rows)
        if (!_signals.hashing.contains(r.readTable(e).id)) r.readTable(e).id,
    ];
  });

  /// Một bước nhỏ (hash / tạo phiên / 1 chunk / complete) để `SyncRepository`
  /// nhường lượt được giữa các bước. `Ok(true)` = còn việc, `Ok(false)` = xong.
  @override
  Future<Result<bool>> uploadStep(String evidenceId) async {
    final read = await guardDatabase(() async {
      final row = await _row(evidenceId);
      if (row == null) return null;
      final incident = await (_db.select(
        _db.incidents,
      )..where((i) => i.id.equals(row.incidentId))).getSingleOrNull();
      return (row: row, owner: incident?.ownerId);
    });
    if (read case Err(:final failure)) return Err(failure);
    final found = read.valueOrNull;
    final row = found?.row;
    if (found == null ||
        row == null ||
        _done.contains(row.state) ||
        _signals.hashing.contains(row.id) ||
        !_isMine(found.owner)) {
      // Bị xoá, đã xong, đang hash ở nền (hash xong sẽ notify lại), hoặc đổi
      // tài khoản giữa vòng gửi.
      return const Ok(false);
    }

    final file = resolve(await _root, row.path); // path tương đối
    // existsSync: lint avoid_slow_async_io (stat vài µs).
    if (!file.existsSync()) {
      return await _mark(row.id, EvidenceState.missingFile);
    }
    // File bị cắt / ghi đè sau khi hash → hash cũ sai. So kích thước trước mỗi
    // bước (một lệnh stat) để dừng ngay, không tải phí cả file rồi mới 422.
    if (await file.length() != row.sizeBytes) {
      return await _mark(row.id, EvidenceState.mismatch);
    }

    // 0. App chết giữa lúc hash → tính lại ở đây (một bước riêng).
    final hash = row.sha256;
    if (hash == null) {
      try {
        final computed = await sha256OfFile(file.path);
        return await _update(
          row.id,
          EvidenceItemsCompanion(
            sha256: Value(computed),
            state: Value(EvidenceState.hashed.name),
          ),
        );
      } on FileSystemException {
        return await _mark(row.id, EvidenceState.missingFile);
      }
    }

    // 1. Chưa có phiên → tạo (idempotent: gửi lại trả phiên cũ + offset server).
    final uploadId = row.uploadId;
    if (uploadId == null) {
      final created = await guardApi(
        () => _client.create(row.toCreateDto(hash)),
      );
      if (created case Err(:final failure)) return Err(failure);
      final s = created.valueOrNull!;
      return await _update(
        row.id,
        EvidenceItemsCompanion(
          uploadId: Value(s.uploadId),
          uploadedBytes: Value(s.offset),
          chunkSize: Value(s.chunkSize),
          state: Value(EvidenceState.uploading.name),
        ),
      );
    }

    // 2. Đủ byte → server tự tính hash.
    if (row.uploadedBytes >= row.sizeBytes) {
      final done = await guardApi(() => _client.complete(uploadId));
      return await switch (done) {
        Ok() => _mark(row.id, EvidenceState.verified),
        Err(failure: RequestFailure(statusCode: 422)) => _mark(
          row.id,
          EvidenceState.mismatch,
        ),
        Err(failure: RequestFailure(statusCode: 409)) => _resync(
          row.id,
          uploadId,
        ),
        Err(failure: RequestFailure(statusCode: 404)) => _resetSession(row.id),
        Err(:final failure) => Err(failure),
      };
    }

    // 3. Một chunk từ offset.
    final length = min(row.chunkSize, row.sizeBytes - row.uploadedBytes);
    // File có thể mất ngay sau lần kiểm exists() ở trên → không để
    // FileSystemException lên SyncRepository (thành lỗi chung, thử lại mãi).
    final Uint8List bytes;
    try {
      bytes = await _readChunk(file.path, row.uploadedBytes, length);
    } on FileSystemException {
      return await _mark(row.id, EvidenceState.missingFile);
    }
    final sent = await guardApi(
      () => _client.patch(uploadId, row.uploadedBytes, bytes),
    );
    return await switch (sent) {
      Ok(value: final offset) => _update(
        row.id,
        EvidenceItemsCompanion(uploadedBytes: Value(offset)),
      ),
      // Offset lệch (app chết sau khi server ghi, server ghi được nửa chunk,
      // mất phản hồi) → hỏi server, bước sau gửi đúng chỗ.
      Err(failure: RequestFailure(statusCode: 409)) => _resync(
        row.id,
        uploadId,
      ),
      // Server mất phiên (khởi động lại / hết hạn) → tạo phiên mới.
      Err(failure: RequestFailure(statusCode: 404)) => _resetSession(row.id),
      Err(:final failure) => Err(failure),
    };
  }

  bool _isMine(String? ownerId) => ownerId != null && ownerId == _user.id;

  // ---------------------------------------------------------------------------
  // Chủ dữ liệu
  // ---------------------------------------------------------------------------

  /// Sự cố đã gửi mà server chưa có đủ: thông tin chưa lên, hoặc còn file
  /// chưa ở trạng thái cuối. Nháp không tính (chưa định gửi).
  static const _pendingSql =
      'i.submitted_at_ms IS NOT NULL AND (i.meta_version > '
      'i.synced_meta_version OR EXISTS (SELECT 1 FROM evidence e WHERE '
      'e.incident_id = i.id AND e.state NOT IN (?, ?, ?)))';

  List<Variable<Object>> get _doneVars => [
    for (final s in _done) Variable.withString(s),
  ];

  @override
  Future<Result<int>> claimUnowned(String userId) => guardDatabase(() async {
    final claimed =
        await (_db.update(_db.incidents)..where((i) => i.ownerId.isNull()))
            .write(IncidentsCompanion(ownerId: Value(userId)));
    if (claimed > 0) _signals.notify();
    return claimed;
  });

  @override
  Future<Result<Map<String, int>>> pendingCountByOwner() => guardDatabase(
    () async {
      final rows = await _db
          .customSelect(
            'SELECT i.owner_id AS owner, COUNT(*) AS n FROM incidents i '
            'WHERE i.owner_id IS NOT NULL AND $_pendingSql '
            'GROUP BY i.owner_id',
            variables: _doneVars,
            readsFrom: {_db.incidents, _db.evidenceItems},
          )
          .get();
      return {for (final r in rows) r.read<String>('owner'): r.read<int>('n')};
    },
  );

  /// Xoá cả sự cố (kể cả file đã lên server – phần đó server giữ), hàng
  /// trước, file sau: chết giữa chừng chỉ còn file mồ côi, `cleanUpFiles`
  /// dọn lúc mở app. Nháp giữ lại.
  @override
  Future<Result<int>> discardPending(String ownerId) => guardDatabase(() async {
    final ids = [
      for (final r
          in await _db
              .customSelect(
                'SELECT i.id AS id FROM incidents i '
                'WHERE i.owner_id = ? AND $_pendingSql',
                variables: [Variable.withString(ownerId), ..._doneVars],
                readsFrom: {_db.incidents, _db.evidenceItems},
              )
              .get())
        r.read<String>('id'),
    ];
    if (ids.isEmpty) return 0;
    final files = await (_db.select(
      _db.evidenceItems,
    )..where((e) => e.incidentId.isIn(ids))).get();
    await _db.transaction(() async {
      await (_db.delete(
        _db.evidenceItems,
      )..where((e) => e.incidentId.isIn(ids))).go();
      await (_db.delete(_db.incidents)..where((i) => i.id.isIn(ids))).go();
    });
    final root = await _root;
    for (final r in files) {
      for (final f in [
        resolve(root, r.path),
        resolve(root, thumbnailPathOf(r.incidentId, r.id)),
      ]) {
        if (f.existsSync()) await f.delete();
      }
    }
    _signals.notify();
    return ids.length;
  });

  /// HEAD → lưu offset thật của server. `Ok(true)`: bước sau gửi đúng chỗ.
  Future<Result<bool>> _resync(String id, String uploadId) async {
    final head = await guardApi(() => _client.head(uploadId));
    return await switch (head) {
      Ok(value: final offset) => _update(
        id,
        EvidenceItemsCompanion(uploadedBytes: Value(offset)),
      ),
      Err(failure: RequestFailure(statusCode: 404)) => _resetSession(id),
      Err(:final failure) => Err(failure),
    };
  }

  /// Bỏ phiên cũ, về `hashed` (hash vẫn đúng) → bước sau tạo phiên từ 0.
  Future<Result<bool>> _resetSession(String id) => _update(
    id,
    EvidenceItemsCompanion(
      uploadId: const Value(null),
      uploadedBytes: const Value(0),
      state: Value(EvidenceState.hashed.name),
    ),
  );

  /// Ghi một thay đổi; `Ok(true)` = còn việc.
  Future<Result<bool>> _update(String id, EvidenceItemsCompanion change) =>
      guardDatabase(() async {
        await (_db.update(
          _db.evidenceItems,
        )..where((e) => e.id.equals(id))).write(change);
        return true;
      });

  /// Trạng thái cuối (verified / mismatch / missingFile) → hết việc.
  Future<Result<bool>> _mark(String id, EvidenceState state) =>
      guardDatabase(() async {
        await (_db.update(_db.evidenceItems)..where((e) => e.id.equals(id)))
            .write(EvidenceItemsCompanion(state: Value(state.name)));
        return false;
      });

  Future<EvidenceRow?> _row(String id) => (_db.select(
    _db.evidenceItems,
  )..where((e) => e.id.equals(id))).getSingleOrNull();

  /// Đọc đúng [length] byte từ [offset] – chỉ một chunk trong RAM, video lớn
  /// không bị đọc cả file.
  static Future<Uint8List> _readChunk(
    String path,
    int offset,
    int length,
  ) async {
    final raf = await File(path).open();
    try {
      await raf.setPosition(offset);
      return await raf.read(length);
    } finally {
      await raf.close();
    }
  }
}
