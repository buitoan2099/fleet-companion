import 'package:dio/dio.dart';
import 'package:fleet_companion/modules/trip/data/models/trip_upload_dto.dart';
import 'package:injectable/injectable.dart';

/// API chuyến đi. Cả hai lệnh đều idempotent theo khoá dữ liệu (id chuyến,
/// `(tripId, seq)`) → hàng đợi đồng bộ gửi lại an toàn. `Idempotency-Key` gửi
/// kèm theo quy ước chung cho request được gửi lại.
@lazySingleton
class TripRemoteSource {
  TripRemoteSource(this._dio);

  final Dio _dio;

  Future<void> putTrip(String id, TripUploadDto trip) async {
    await _dio.put<void>(
      '/trips/$id',
      data: trip.toJson(),
      options: Options(headers: {'Idempotency-Key': 'trip:$id'}),
    );
  }

  /// Trả `ackSeq`: seq lớn nhất server có đủ (liền mạch từ 1).
  Future<int> putPoints(String id, List<TrackPointUploadDto> points) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/trips/$id/points',
      data: {
        'points': [for (final p in points) p.toJson()],
      },
      options: Options(
        headers: {
          'Idempotency-Key':
              'trip:$id:points:${points.first.seq}-${points.last.seq}',
        },
      ),
    );
    return PointsAckDto.fromJson(res.data!).ackSeq;
  }

  /// Mọi điểm server đang có của chuyến, theo seq (màn chi tiết khi điểm trên
  /// máy đã bị dọn).
  Future<List<TrackPointUploadDto>> getPoints(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('/trips/$id/points');
    return TripPointsDto.fromJson(res.data!).points;
  }
}
