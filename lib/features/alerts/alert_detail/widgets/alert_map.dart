import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/ui/map/base_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Đoạn lộ trình quanh thời điểm cảnh báo (primary 50%) + điểm sự kiện màu
/// theo loại cảnh báo, tự thu / phóng vừa đoạn đó.
class AlertMap extends StatefulWidget {
  const AlertMap({
    required this.track,
    required this.at,
    required this.color,
    this.tileProvider,
    super.key,
  });

  /// ≥ 1 điểm.
  final List<TrackPoint> track;
  final TrackPoint? at;
  final Color color;

  /// Chỉ test truyền (không tải ảnh nền qua mạng).
  final TileProvider? tileProvider;

  @override
  State<AlertMap> createState() => _AlertMapState();
}

class _AlertMapState extends State<AlertMap> {
  final _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = [for (final p in widget.track) LatLng(p.lat, p.lng)];
    final at = widget.at;
    final event = at == null ? null : LatLng(at.lat, at.lng);
    return BaseMap(
      controller: _controller,
      initialCenter: event ?? route.first,
      route: route,
      event: event,
      eventColor: widget.color,
      fitRoute: true,
      tileProvider: widget.tileProvider,
    );
  }
}
