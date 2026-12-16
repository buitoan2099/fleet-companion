import 'dart:io';

import 'package:fleet_companion/modules/evidence/data/models/evidence_upload_dto.dart';
import 'package:fleet_companion/modules/evidence/data/sources/local/evidence_files.dart';
import 'package:fleet_companion/modules/evidence/domain/entities/evidence.dart';
import 'package:fleet_companion/modules/evidence/domain/entities/incident.dart';
import 'package:fleet_companion/shared/database/app_database.dart';

/// Dòng Drift ↔ entity ↔ DTO gửi server. Chỉ lớp data dùng.

extension EvidenceRowMapper on EvidenceRow {
  EvidenceState get stateEnum => EvidenceState.values.asNameMap()[state]!;

  Evidence toEntity(Directory root, {bool draft = false}) {
    final video = mime.startsWith('video/');
    return Evidence(
      id: id,
      incidentId: incidentId,
      fileName: fileName,
      kind: video ? EvidenceKind.video : EvidenceKind.photo,
      sizeBytes: sizeBytes,
      state: stateEnum,
      uploadedBytes: uploadedBytes,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
      sha256: sha256,
      localPath: resolve(root, path).path,
      thumbnailPath: video
          ? resolve(root, thumbnailPathOf(incidentId, id)).path
          : null,
      duration: durationMs == null ? null : Duration(milliseconds: durationMs!),
      draft: draft,
    );
  }

  CreateUploadDto toCreateDto(String hash) => CreateUploadDto(
    incidentId: incidentId,
    fileName: fileName,
    size: sizeBytes,
    sha256: hash,
    mime: mime,
  );
}

extension IncidentRowMapper on IncidentRow {
  Incident toEntity() => Incident(
    id: id,
    type: IncidentType.values.asNameMap()[type] ?? IncidentType.other,
    occurredAt: DateTime.fromMillisecondsSinceEpoch(occurredAtMs, isUtc: true),
    note: note,
    tripId: tripId,
    lat: lat,
    lng: lng,
    submittedAt: submittedAtMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(submittedAtMs!, isUtc: true),
  );

  IncidentUploadDto toUploadDto() => IncidentUploadDto(
    type: type,
    occurredAt: DateTime.fromMillisecondsSinceEpoch(occurredAtMs, isUtc: true),
    tripId: tripId,
    note: note,
    lat: lat,
    lng: lng,
  );
}
