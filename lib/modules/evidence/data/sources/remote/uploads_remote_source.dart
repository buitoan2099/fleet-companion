import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fleet_companion/modules/evidence/data/models/evidence_upload_dto.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class UploadsRemoteSource {
  UploadsRemoteSource(this._dio);
  final Dio _dio;
  Future<UploadSessionDto> create(CreateUploadDto body) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/uploads',
      data: body.toJson(),
    );
    return UploadSessionDto.fromJson(res.data!);
  }

  Future<int> head(String uploadId) async {
    final res = await _dio.head<void>('/uploads/$uploadId');
    return _offset(res);
  }

  static int _offset(Response<void> res) =>
      int.parse(res.headers.value('upload-offset') ?? '0');

  Future<int> patch(String uploadId, int offset, Uint8List bytes) async {
    final res = await _dio.patch<void>(
      '/uploads/$uploadId',
      data: bytes,
      options: Options(
        headers: {
          'Upload-Offset': offset,
          Headers.contentTypeHeader: 'application/offset+octet-stream',
        },
        sendTimeout: const Duration(seconds: 60),
      ),
    );
    return _offset(res);
  }

  Future<void> complete(String uploadId) =>
      _dio.post<void>('/uploads/$uploadId/complete');

  Future<void> putIncident(String id, IncidentUploadDto body) =>
      _dio.put<void>('/incidents/$id', data: body.toJson());

  Future<ServerIncidentDto> getIncident(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('/incidents/$id');
    return ServerIncidentDto.fromJson(res.data!);
  }

  /// Server xoá hẳn phiên + file; gọi lại → 404 (repository coi như đã xoá).
  Future<void> deleteEvidence(String incidentId, String uploadId) =>
      _dio.delete<void>('/incidents/$incidentId/evidence/$uploadId');
}
