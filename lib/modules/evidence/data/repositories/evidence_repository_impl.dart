import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/evidence/data/mappers/evidence_row_mappers.dart';
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_signals.dart';
import 'package:fleet_companion/modules/evidence/data/sources/local/evidence_files.dart';
import 'package:fleet_companion/modules/evidence/data/sources/local/mp4_duration.dart';
import 'package:fleet_companion/modules/evidence/data/sources/local/video_thumbnailer.dart';
import 'package:fleet_companion/modules/evidence/data/sources/remote/uploads_remote_source.dart';
import 'package:fleet_companion/modules/evidence/domain/entities/evidence.dart';
import 'package:fleet_companion/modules/evidence/domain/entities/incident.dart';
import 'package:fleet_companion/modules/evidence/domain/repositories/evidence_repository.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:fleet_companion/shared/session/contracts/current_user.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Sự cố + file bằng chứng trên máy (Drift + thư mục `<support>/evidence`).
///
/// Thứ tự thêm file để app chết ở đâu cũng không hỏng: copy (`.tmp` →
/// `rename`) → ghi hàng `hashing` → hash ở nền → `hashed`. Chết khi copy →
/// [cleanUpFiles] dọn lúc mở app; chết khi hash → bộ gửi hash lại.
///
/// Nháp → gửi: file thêm vào sự cố chưa gửi (`submittedAtMs == null`) chỉ nằm
/// trên máy, bộ gửi bỏ qua; [submit] đánh dấu đã gửi → bộ gửi tải lên. Sau khi
/// gửi, xoá file = xoá trên server trước rồi mới xoá trên máy.
///
/// Video: thêm file thì đọc thời lượng + tạo ảnh thu nhỏ (`.thumbs/`) trước
/// khi ghi hàng → tile hiện đủ ngay. Lỗi hai việc này chỉ mất phần xem trước.
///
/// Sự cố có chủ (người tạo); danh sách và tổng tải chỉ tính sự cố của người
/// đang đăng nhập.
@LazySingleton(as: EvidenceRepository)
class EvidenceRepositoryImpl implements EvidenceRepository {
  EvidenceRepositoryImpl(
    AppDatabase db,
    EvidenceSignals signals,
    UploadsRemoteSource client,
    VideoThumbnailer thumbnailer,
    CurrentUser user,
  ) : this.withOptions(db, signals, client, user, thumbnailer: thumbnailer);

  @visibleForTesting
  EvidenceRepositoryImpl.withOptions(
    this._db,
    this._signals,
    this._remote,
    this._user, {
    VideoThumbnailer? thumbnailer,
    Future<Directory> Function()? root,
    DateTime Function()? now,
    String Function()? newId,
  }) : _thumbnailer = thumbnailer ?? VideoThumbnailer(),
       _rootOf = root ?? evidenceRoot,
       _now = now ?? DateTime.now,
       _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final EvidenceSignals _signals;
  final UploadsRemoteSource _remote;
  final CurrentUser _user;
  final VideoThumbnailer _thumbnailer;
  final Future<Directory> Function() _rootOf;
  final DateTime Function() _now;
  final String Function() _newId;

  /// Lấy một lần, dùng lại: DB lưu đường dẫn tương đối với thư mục này (iOS
  /// đổi đường dẫn container sau mỗi lần cập nhật app).
  late final Future<Directory> _root = _rootOf();

  /// Hash đang chạy ở nền – test chờ cho xong.
  final _hashJobs = <Future<void>>{};

  @visibleForTesting
  Future<void> idle() => Future.wait([..._hashJobs]);

  // ---------------------------------------------------------------------------
  // Sự cố
  // ---------------------------------------------------------------------------

  /// Chỉ ghi Drift, không gọi API → báo được cả khi mất mạng. Id do app tạo
  /// để gắn file ngay và để server nhận gửi lại không trùng (`PUT` theo id).
  /// `metaVersion` mặc định 1 > `syncedMetaVersion` 0 → bộ gửi thấy cần gửi.
  @override
  Future<Result<String>> createIncident({
    required IncidentType type,
    String? tripId,
    double? lat,
    double? lng,
  }) => guardDatabase(() async {
    final id = _newId();
    await _db
        .into(_db.incidents)
        .insert(
          IncidentsCompanion.insert(
            id: id,
            type: type.name,
            tripId: Value(tripId),
            lat: Value(lat),
            lng: Value(lng),
            occurredAtMs: _now().millisecondsSinceEpoch,
            ownerId: Value(_user.id),
          ),
        );
    _signals.notify(); // có việc mới cho bộ đồng bộ
    return id;
  });

  /// Phát lại mỗi khi hàng đổi (vd ghi chú); `null` khi sự cố bị xoá.
  @override
  Stream<Incident?> watchIncident(String incidentId) =>
      (_db.select(_db.incidents)..where((i) => i.id.equals(incidentId)))
          .watchSingleOrNull()
          .map((row) => row?.toEntity());

  /// Chủ lấy lúc bắt đầu nghe: đổi tài khoản thì màn đã đóng (router về
  /// màn đăng nhập), lần mở sau nghe lại.
  Expression<bool> _mine($IncidentsTable i) {
    final id = _user.id;
    return id == null ? const Constant(false) : i.ownerId.equals(id);
  }

  @override
  Stream<List<IncidentOverview>> watchIncidents() {
    final i = _db.incidents;
    final e = _db.evidenceItems;
    final query =
        _db.select(i).join([leftOuterJoin(e, e.incidentId.equalsExp(i.id))])
          ..where(_mine(i))
          ..orderBy([OrderingTerm.desc(i.occurredAtMs)]);
    return query.watch().map((rows) {
      // Map giữ thứ tự thêm = thứ tự sự cố mới nhất trước.
      final byId = <String, IncidentOverview>{};
      for (final r in rows) {
        final incident = r.readTable(i);
        var item =
            byId[incident.id] ??
            IncidentOverview(incident: incident.toEntity());
        if (r.readTableOrNull(e) case final file?) {
          final state = file.stateEnum;
          item = item.copyWith(
            fileCount: item.fileCount + 1,
            activeCount: item.activeCount + (state.isActive ? 1 : 0),
            errorCount: item.errorCount + (state.isError ? 1 : 0),
          );
        }
        byId[incident.id] = item;
      }
      return byId.values.toList();
    });
  }

  /// Tăng `metaVersion` cùng câu lệnh → bộ gửi biết còn phải gửi; app chết
  /// cũng không có cảnh ghi chú đã đổi mà phiên bản chưa tăng. `note != ?`:
  /// ghi y như cũ (mất focus mà không sửa) thì không tăng, không gửi thừa.
  @override
  Future<Result<Unit>> updateNote(String incidentId, String note) =>
      guardDatabase(() async {
        final changed = await _db.customUpdate(
          'UPDATE incidents SET note = ?, meta_version = meta_version + 1 '
          'WHERE id = ? AND note != ?',
          variables: [
            Variable.withString(note),
            Variable.withString(incidentId),
            Variable.withString(note),
          ],
          updates: {_db.incidents},
        );
        if (changed > 0) _signals.notify();
        return unit;
      });

  /// Chỉ ghi mốc gửi; bộ gửi thấy sự cố + file "đã gửi" thì tải lên (cả khi
  /// đang mất mạng: có mạng lại tự gửi). `IS NULL`: bấm hai lần không đổi mốc.
  @override
  Future<Result<Unit>> submit(String incidentId) => guardDatabase(() async {
    final changed = await _db.customUpdate(
      'UPDATE incidents SET submitted_at_ms = ? '
      'WHERE id = ? AND submitted_at_ms IS NULL',
      variables: [
        Variable.withInt(_now().millisecondsSinceEpoch),
        Variable.withString(incidentId),
      ],
      updates: {_db.incidents},
    );
    if (changed > 0) _signals.notify();
    return unit;
  });

  /// Đối chiếu với server sau khi tải xong: file máy ghi `verified` mà server
  /// không có (server khởi động lại, mất dữ liệu) → về `hashed` để tải lại.
  /// Server không có cả sự cố (404) → gửi lại sự cố + mọi file.
  @override
  Future<Result<Unit>> refreshFromServer(String incidentId) async {
    final got = await guardApi(() => _remote.getIncident(incidentId));
    final Set<String> onServer;
    switch (got) {
      case Ok(:final value):
        onServer = {for (final e in value.evidence) e.uploadId};
      case Err(failure: RequestFailure(statusCode: 404)):
        onServer = const {};
      case Err(:final failure):
        return Err(failure);
    }
    return await guardDatabase(() async {
      if (got.isErr) {
        await _db.customUpdate(
          'UPDATE incidents SET synced_meta_version = 0 WHERE id = ?',
          variables: [Variable.withString(incidentId)],
          updates: {_db.incidents},
        );
      }
      final rows =
          await (_db.select(_db.evidenceItems)..where(
                (e) =>
                    e.incidentId.equals(incidentId) &
                    e.state.equals(EvidenceState.verified.name),
              ))
              .get();
      final lost = [
        for (final r in rows)
          if (!onServer.contains(r.uploadId)) r.id,
      ];
      if (lost.isNotEmpty) {
        await (_db.update(
          _db.evidenceItems,
        )..where((e) => e.id.isIn(lost))).write(
          EvidenceItemsCompanion(
            uploadId: const Value(null),
            uploadedBytes: const Value(0),
            state: Value(EvidenceState.hashed.name),
          ),
        );
      }
      if (got.isErr || lost.isNotEmpty) _signals.notify();
      return unit;
    });
  }

  // ---------------------------------------------------------------------------
  // File
  // ---------------------------------------------------------------------------

  /// Thứ tự: copy → ghi hàng → hash ở nền (xem doc class). Trả về ngay sau khi
  /// ghi hàng, không chờ hash – video lớn hash mất vài giây.
  @override
  Future<Result<Evidence>> addFile({
    required String incidentId,
    required String sourcePath,
    required EvidenceKind kind,
  }) => guardDatabase(() async {
    final root = await _root;
    final id = _newId();
    final name = sourcePath.split(Platform.pathSeparator).last;
    final dot = name.lastIndexOf('.');
    final ext = dot < 0 ? '' : name.substring(dot).toLowerCase();
    final relative = relativePathOf(incidentId, id, ext);

    // 1. Chuyển file vào thư mục app. Chết ở đây: chỉ còn .tmp / file chưa có
    // hàng → dọn lúc mở app.
    final file = await moveIntoApp(
      root: root,
      sourcePath: sourcePath,
      relativePath: relative,
    );
    final size = await file.length();
    final video = kind == EvidenceKind.video;

    // 1b. Video: thời lượng + ảnh thu nhỏ. Chết ở đây: ảnh không có hàng →
    // dọn lúc mở app như file copy dở.
    Duration? duration;
    if (video) {
      duration = await mp4Duration(file);
      final thumb = resolve(root, thumbnailPathOf(incidentId, id));
      await thumb.parent.create(recursive: true);
      await _thumbnailer.write(video: file.path, jpeg: thumb.path);
    }

    // 2. Hàng `hashing`, sha256 = null. Chết sau bước này: bộ gửi hash lại.
    await _db
        .into(_db.evidenceItems)
        .insert(
          EvidenceItemsCompanion.insert(
            id: id,
            incidentId: incidentId,
            path: relative,
            fileName: name,
            mime: mimeOf(ext, video: video),
            sizeBytes: size,
            state: EvidenceState.hashing.name,
            createdAtMs: _now().millisecondsSinceEpoch,
            durationMs: Value(duration?.inMilliseconds),
          ),
        );

    // 3. Hash ở nền: UI thấy tile ngay với trạng thái "đang kiểm".
    _hashInBackground(id, file.path);

    final row = await _row(id);
    return row!.toEntity(root);
  });

  /// Không await: đánh dấu [EvidenceSignals.hashing] để bộ gửi không hash
  /// trùng; xong (kể cả lỗi) thì bỏ đánh dấu và báo bộ gửi.
  void _hashInBackground(String id, String path) {
    _signals.hashing.add(id);
    late final Future<void> job;
    job = _hash(id, path).whenComplete(() {
      _signals.hashing.remove(id);
      _hashJobs.remove(job);
      _signals.notify(); // hash xong → có việc cho bộ gửi
    });
    _hashJobs.add(job);
  }

  /// Hash trong isolate, đọc theo stream (không nạp cả file vào RAM).
  Future<void> _hash(String id, String path) async {
    final String hash;
    try {
      hash = await sha256OfFile(path);
    } on FileSystemException {
      await guardDatabase(() => _setState(id, EvidenceState.missingFile));
      return;
    }
    // Chỉ ghi khi vẫn đang `hashing`: trong lúc hash file có thể đã bị xoá
    // hoặc đổi trạng thái → không ghi đè.
    await guardDatabase(
      () =>
          (_db.update(_db.evidenceItems)..where(
                (e) =>
                    e.id.equals(id) &
                    e.state.equals(EvidenceState.hashing.name),
              ))
              .write(
                EvidenceItemsCompanion(
                  sha256: Value(hash),
                  state: Value(EvidenceState.hashed.name),
                ),
              ),
    );
  }

  /// Danh sách màn Ghi nhận sự cố, mới nhất trước. Tiến độ tải do bộ gửi ghi vào DB →
  /// stream tự phát lại, UI không cần được báo riêng.
  /// Join sự cố để biết file còn là nháp; gửi sự cố → stream tự phát lại.
  @override
  Stream<List<Evidence>> watchEvidence(String incidentId) {
    final e = _db.evidenceItems;
    final i = _db.incidents;
    final query =
        _db.select(e).join([leftOuterJoin(i, i.id.equalsExp(e.incidentId))])
          ..where(e.incidentId.equals(incidentId))
          ..orderBy([OrderingTerm.desc(e.createdAtMs)]);
    return query.watch().asyncMap((rows) async {
      final root = await _root;
      return [
        for (final r in rows)
          r
              .readTable(e)
              .toEntity(
                root,
                draft: r.readTableOrNull(i)?.submittedAtMs == null,
              ),
      ];
    });
  }

  /// Tổng cho nút tròn nổi – chỉ file của sự cố đã gửi (nháp không tải).
  /// Lấy cả file `verified`: [summaryOf] cần để tính % của sự cố còn đang tải
  /// (mỗi sự cố ≤ 4 file nên số hàng nhỏ). `distinct` để không rebuild khi
  /// tổng không đổi.
  @override
  Stream<UploadSummary> watchSummary() {
    final e = _db.evidenceItems;
    final i = _db.incidents;
    final query =
        _db.select(e).join([innerJoin(i, i.id.equalsExp(e.incidentId))])
          ..where(i.submittedAtMs.isNotNull() & _mine(i))
          ..orderBy([OrderingTerm.desc(e.createdAtMs)]);
    return query
        .watch()
        .map(
          (rows) => summaryOf([
            for (final r in rows) (r.readTable(e), r.readTable(i)),
          ]),
        )
        .distinct();
  }

  static IncidentUpload _uploadOf(Incident i) =>
      IncidentUpload(incidentId: i.id, type: i.type, occurredAt: i.occurredAt);

  /// File chưa xong → tổng cho nút nổi, cả chung lẫn theo từng sự cố.
  /// File đã xong (`verified`) của sự cố **còn file đang tải** tính vào byte
  /// (đủ 100%) nhưng không vào số đếm → một file xong thì % không tụt.
  /// [rows] mới nhất trước.
  @visibleForTesting
  static UploadSummary summaryOf(List<(EvidenceRow, IncidentRow)> rows) {
    var active = 0;
    var errors = 0;
    var uploaded = 0;
    var total = 0;
    final uploading = {
      for (final (r, _) in rows)
        if (r.stateEnum.isActive) r.incidentId,
    };
    // Map giữ thứ tự thêm → sự cố có file mới nhất đứng đầu.
    final byIncident = <String, IncidentUpload>{};
    for (final (r, incident) in rows) {
      final state = r.stateEnum;
      final isActive = state.isActive;
      final doneInBatch =
          state == EvidenceState.verified && uploading.contains(r.incidentId);
      if (!isActive && !state.isError && !doneInBatch) continue;
      final item = byIncident[r.incidentId] ?? _uploadOf(incident.toEntity());
      if (doneInBatch) {
        uploaded += r.sizeBytes;
        total += r.sizeBytes;
        byIncident[r.incidentId] = item.copyWith(
          doneCount: item.doneCount + 1,
          uploadedBytes: item.uploadedBytes + r.sizeBytes,
          totalBytes: item.totalBytes + r.sizeBytes,
        );
      } else if (isActive) {
        active++;
        uploaded += r.uploadedBytes;
        total += r.sizeBytes;
        byIncident[r.incidentId] = item.copyWith(
          activeCount: item.activeCount + 1,
          uploadedBytes: item.uploadedBytes + r.uploadedBytes,
          totalBytes: item.totalBytes + r.sizeBytes,
        );
      } else {
        errors++;
        byIncident[r.incidentId] = item.copyWith(
          errorCount: item.errorCount + 1,
        );
      }
    }
    final incidents = byIncident.values.toList();
    return UploadSummary(
      activeCount: active,
      errorCount: errors,
      uploadedBytes: uploaded,
      totalBytes: total,
      latestIncidentId: incidents.firstOrNull?.incidentId,
      incidents: incidents,
    );
  }

  /// "Tải lại từ đầu" (sau `mismatch`): đo lại, hash lại, bỏ phiên cũ.
  @override
  Future<Result<Unit>> restart(String evidenceId) => guardDatabase(() async {
    final row = await _row(evidenceId);
    if (row == null) return unit;
    final file = resolve(await _root, row.path);
    // existsSync: lint avoid_slow_async_io.
    if (!file.existsSync()) {
      await _setState(evidenceId, EvidenceState.missingFile);
      return unit;
    }
    // File có thể đã đổi (kích thước) → đo lại, hash lại, phiên mới từ 0.
    await (_db.update(
      _db.evidenceItems,
    )..where((e) => e.id.equals(evidenceId))).write(
      EvidenceItemsCompanion(
        sizeBytes: Value(await file.length()),
        sha256: const Value(null),
        uploadId: const Value(null),
        uploadedBytes: const Value(0),
        state: Value(EvidenceState.hashing.name),
      ),
    );
    _hashInBackground(evidenceId, file.path);
    return unit;
  });

  /// Sự cố đã gửi và file đã có phiên trên server → xoá trên server trước
  /// (lỗi mạng → trả lỗi, giữ nguyên file để thử lại; 404 = server đã không
  /// còn → coi như xong). Rồi xoá hàng trước, file sau: chết giữa chừng chỉ
  /// còn file mồ côi ([cleanUpFiles] dọn), không còn hàng trỏ tới file đã mất.
  @override
  Future<Result<Unit>> delete(String evidenceId) async {
    final read = await guardDatabase(() async {
      final row = await _row(evidenceId);
      if (row == null) return null;
      final incident = await (_db.select(
        _db.incidents,
      )..where((i) => i.id.equals(row.incidentId))).getSingleOrNull();
      return (row: row, submitted: incident?.submittedAtMs != null);
    });
    if (read case Err(:final failure)) return Err(failure);
    final found = read.valueOrNull;
    if (found == null) return const Ok(unit);
    final row = found.row;
    final uploadId = row.uploadId;
    if (found.submitted && uploadId != null) {
      final sent = await guardApi(
        () => _remote.deleteEvidence(row.incidentId, uploadId),
      );
      switch (sent) {
        case Ok() || Err(failure: RequestFailure(statusCode: 404)):
          break;
        case Err(:final failure):
          return Err(failure);
      }
    }
    return await _deleteLocal(row);
  }

  Future<Result<Unit>> _deleteLocal(EvidenceRow row) => guardDatabase(() async {
    final evidenceId = row.id;
    await (_db.delete(
      _db.evidenceItems,
    )..where((e) => e.id.equals(evidenceId))).go();
    final root = await _root;
    for (final f in [
      resolve(root, row.path),
      resolve(root, thumbnailPathOf(row.incidentId, row.id)),
    ]) {
      if (f.existsSync()) await f.delete();
    }
    return unit;
  });

  /// Gọi lúc mở app (bootstrap): xoá `.tmp` (copy dở) và file không có hàng
  /// (app chết giữa copy và insert, hoặc giữa xoá hàng và xoá file).
  @override
  Future<Result<Unit>> cleanUpFiles() => guardDatabase(() async {
    final rows = await _db.select(_db.evidenceItems).get();
    final removed = await removeOrphanFiles(await _root, {
      for (final r in rows) ...[r.path, thumbnailPathOf(r.incidentId, r.id)],
    });
    if (removed > 0) debugPrint('Evidence: đã dọn $removed file mồ côi');
    return unit;
  });

  Future<EvidenceRow?> _row(String id) => (_db.select(
    _db.evidenceItems,
  )..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<void> _setState(String id, EvidenceState state) =>
      (_db.update(_db.evidenceItems)..where((e) => e.id.equals(id))).write(
        EvidenceItemsCompanion(state: Value(state.name)),
      );
}
