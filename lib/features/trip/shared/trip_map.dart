import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/map/base_map.dart';
import 'package:fleet_companion/shared/ui/widgets/icon_square_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Bản đồ toàn màn của chuyến đang ghi: tự theo xe; người dùng kéo bản đồ →
/// ngừng theo, nút "Về vị trí của tôi" nổi bật (viền primary) để theo lại.
///
/// [topLeading] (chip trạng thái) nằm cùng hàng với nút, trên bản đồ.
class TripMap extends StatefulWidget {
  const TripMap({
    required this.points,
    required this.topLeading,
    this.tileProvider,
    super.key,
  });

  final List<TrackPoint> points;
  final Widget topLeading;

  /// Chỉ test truyền (không tải ảnh nền qua mạng).
  final TileProvider? tileProvider;

  /// Chưa có điểm nào: tạm đặt ở trung tâm TP.HCM, đợi GPS.
  static const _fallback = LatLng(10.7769, 106.7009);

  @override
  State<TripMap> createState() => _TripMapState();
}

class _TripMapState extends State<TripMap> {
  /// Mức phóng khi bấm nút vị trí (bằng `initialZoom` mặc định của [BaseMap]).
  static const _recenterZoom = 16.0;

  final _controller = MapController();
  var _following = true;

  /// Bản đồ đã dựng xong (`onMapReady`) → mới gọi `move` được.
  var _ready = false;

  @override
  void didUpdateWidget(TripMap old) {
    super.didUpdateWidget(old);
    if (widget.points.lastOrNull != old.points.lastOrNull) _follow();
  }

  /// Bản đồ dựng xong: lúc mở màn thường chưa có điểm (tâm = dự phòng), hoặc
  /// điểm đã đến trước khi kịp `move` → kéo tới điểm cuối ngay.
  void _onMapReady() {
    _ready = true;
    _follow();
  }

  /// Đang theo xe → đưa điểm cuối vào giữa. Chưa dựng xong thì bỏ qua
  /// ([_onMapReady] làm lại).
  void _follow({double? zoom}) {
    final last = widget.points.lastOrNull;
    if (!_following || !_ready || last == null) return;
    _controller.move(
      LatLng(last.lat, last.lng),
      zoom ?? _controller.camera.zoom,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _recenter() {
    setState(() => _following = true);
    // Bấm "vị trí của tôi" sau khi đã thu nhỏ → về mức phóng mặc định.
    _follow(zoom: _recenterZoom);
  }

  @override
  Widget build(BuildContext context) {
    final route = [for (final p in widget.points) LatLng(p.lat, p.lng)];
    final colors = context.appColors;
    return Stack(
      children: [
        Positioned.fill(
          child: BaseMap(
            controller: _controller,
            initialCenter: route.lastOrNull ?? TripMap._fallback,
            route: route,
            start: route.firstOrNull,
            current: route.lastOrNull,
            tileProvider: widget.tileProvider,
            onMapReady: _onMapReady,
            onPositionChanged: (camera, hasGesture) {
              if (hasGesture && _following) setState(() => _following = false);
            },
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + AppSpacing.md,
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: widget.topLeading,
                ),
              ),
              DecoratedBox(
                // Không theo xe → viền primary để người dùng thấy nút.
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: _following
                      ? null
                      : Border.all(color: colors.primary, width: 2),
                ),
                child: IconSquareButton(
                  icon: AppIcons.navigation,
                  tooltip: context.lang.tripMyLocation,
                  onPressed: _recenter,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
