import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/ui.dart';
import '../../model/tracking.dart';

extension on GeoPoint {
  LatLng get onMap => LatLng(latitude, longitude);
}

/// The way, the target, and something that moves smoothly between them.
class TrackingMap extends ConsumerStatefulWidget {
  const TrackingMap(this.tracking, {super.key});

  final Tracking tracking;

  @override
  ConsumerState<TrackingMap> createState() => _TrackingMapState();
}

class _TrackingMapState extends ConsumerState<TrackingMap> {
  static const String _tiles = String.fromEnvironment(
    'MAP_TILES',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );

  final MapController _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  CameraFit get _everything => CameraFit.coordinates(
    coordinates: [
      widget.tracking.target.onMap,
      ?widget.tracking.position?.point.onMap,
      for (final point in widget.tracking.route) point.onMap,
    ],
    padding: EdgeInsets.all(48.r),
    maxZoom: 16,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tracking = widget.tracking;
    final position = tracking.position;
    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCameraFit: _everything,
            backgroundColor: colors.surfaceMuted,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: _tiles,
              // OpenStreetMap wants to know which app is asking.
              userAgentPackageName: ref.read(appVersionProvider).packageId,
            ),
            if (tracking.route.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [for (final point in tracking.route) point.onMap],
                    strokeWidth: 5,
                    color: colors.primary,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: tracking.target.onMap,
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 40,
                    color: colors.danger,
                  ),
                ),
              ],
            ),
            if (position != null) _MovingMarker(position),
            // The map providers want to be named.
            SimpleAttributionLayer(
              builder: (_) => const Text('© OpenStreetMap contributors'),
            ),
          ],
        ),
        PositionedDirectional(
          end: 12.w,
          top: 12.h,
          child: FloatingActionButton.small(
            heroTag: null,
            tooltip: context.l10n.trackingMe,
            onPressed: () => _map.fitCamera(_everything),
            child: const Icon(Icons.center_focus_strong_rounded),
          ),
        ),
      ],
    );
  }
}

/// Glides to every new position instead of jumping.
class _MovingMarker extends StatelessWidget {
  const _MovingMarker(this.position);

  final TrackedPosition position;

  static const Duration _time = Duration(seconds: 2);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TweenAnimationBuilder<GeoPoint>(
      tween: _GeoTween(end: position.point),
      duration: context.prefersLessMotion ? Duration.zero : _time,
      builder: (context, point, _) => MarkerLayer(
        markers: [
          Marker(
            point: point.onMap,
            width: 44,
            height: 44,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: colors.surface, width: 3),
              ),
              child: Transform.rotate(
                angle: (position.heading ?? 0) * pi / 180,
                child: Icon(
                  position.heading == null
                      ? Icons.circle
                      : Icons.navigation_rounded,
                  size: position.heading == null ? 14 : 24,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GeoTween extends Tween<GeoPoint> {
  _GeoTween({super.end});

  @override
  GeoPoint lerp(double t) => begin!.lerp(end!, t);
}
