import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/ui/map/base_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Lộ trình đã rút gọn trong khung cố định: điểm đầu xanh, điểm cuối đỏ, tự
/// thu / phóng vừa cả lộ trình.
class TripRouteMap extends StatefulWidget {
  const TripRouteMap({required this.route, this.tileProvider, super.key});

  /// ≥ 1 điểm.
  final List<TrackPoint> route;

  /// Chỉ test truyền (không tải ảnh nền qua mạng).
  final TileProvider? tileProvider;

  @override
  State<TripRouteMap> createState() => _TripRouteMapState();
}

class _TripRouteMapState extends State<TripRouteMap> {
  final _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = [for (final p in widget.route) LatLng(p.lat, p.lng)];
    return BaseMap(
      controller: _controller,
      initialCenter: route.first,
      route: route,
      start: route.first,
      end: route.length > 1 ? route.last : null,
      fitRoute: true,
      tileProvider: widget.tileProvider,
    );
  }
}
