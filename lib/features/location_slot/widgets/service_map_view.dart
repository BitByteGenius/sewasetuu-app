import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Clean single-file interactive map wrapper powered by CartoDB Voyager tiles.
///
/// Renders light-gray/pastel Blinkit & Urban Company style street tiles with
/// zero API key required.
// TODO: Swap FlutterMap inside this wrapper with GoogleMap widget when API key is configured.
class ServiceMapView extends StatelessWidget {
  final MapController mapController;
  final double initialLatitude;
  final double initialLongitude;
  final double initialZoom;
  final bool isDark;
  final VoidCallback? onDragStart;
  final void Function(double latitude, double longitude)? onCenterSettled;

  const ServiceMapView({
    super.key,
    required this.mapController,
    required this.initialLatitude,
    required this.initialLongitude,
    this.initialZoom = 15.5,
    this.isDark = false,
    this.onDragStart,
    this.onCenterSettled,
  });

  static const String _voyagerLightUrl =
      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png';
  static const String _voyagerDarkUrl =
      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png';

  @override
  Widget build(BuildContext context) {
    final fallbackBg =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

    return ColoredBox(
      color: fallbackBg,
      child: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: LatLng(initialLatitude, initialLongitude),
          initialZoom: initialZoom,
          minZoom: 4.0,
          maxZoom: 19.0,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
          onMapEvent: (event) {
            if (event is MapEventMoveStart) {
              if (event.source != MapEventSource.mapController) {
                onDragStart?.call();
              }
            } else if (event is MapEventMoveEnd ||
                event is MapEventFlingAnimationEnd ||
                event is MapEventDoubleTapZoomEnd) {
              final center = event.camera.center;
              onCenterSettled?.call(center.latitude, center.longitude);
            }
          },
        ),
        children: [
          TileLayer(
            urlTemplate: isDark ? _voyagerDarkUrl : _voyagerLightUrl,
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: 'com.sewasetu.app',
            maxNativeZoom: 19,
            retinaMode: false,
            errorTileCallback: (_, __, ___) {
              // Fail silently when offline or in headless widget test environments.
            },
          ),
        ],
      ),
    );
  }
}
