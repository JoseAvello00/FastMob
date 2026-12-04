import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../places/place.dart';

/// Free map tiles. OpenStreetMap needs no API key; its tile policy asks for
/// light use and a real app identifier (fine for a class project). For
/// production, point [urlTemplate] at a hosted provider.
abstract final class MapTiles {
  static const String urlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String userAgentPackageName = 'dev.fastmob.app';
  static const String attribution = '© OpenStreetMap';
}

/// Extra point drawn on a [CityMap], such as a charging station.
class CityMapPin {
  const CityMapPin({
    required this.id,
    required this.point,
    this.icon = Icons.ev_station_rounded,
    this.label,
    this.onTap,
    this.highlighted = false,
  });

  final String id;
  final LatLng point;
  final IconData icon;

  /// Tooltip text (also read by screen readers).
  final String? label;
  final VoidCallback? onTap;

  /// Drawn bigger, for the selected pin.
  final bool highlighted;
}

/// Map of Palmas with the origin, an optional destination and the line
/// between them, plus optional [pins].
///
/// The camera fits both points inside the area left by [padding] (pass the
/// height of the panels drawn over the map). Changing [destination] rebuilds
/// the map, so the camera fits the new route.
class CityMap extends StatefulWidget {
  const CityMap({
    required this.origin,
    super.key,
    this.destination,
    this.padding = EdgeInsets.zero,
    this.interactive = true,
    this.pulseOrigin = false,
    this.pins = const [],
    this.fitPins = false,
  });

  final LatLng origin;
  final LatLng? destination;
  final EdgeInsets padding;
  final bool interactive;

  /// Animated rings around the origin while looking for a driver.
  final bool pulseOrigin;

  /// Extra markers (green, electric): charging stations of the driver area.
  final List<CityMapPin> pins;

  /// Fit the camera to the pins too (otherwise only origin + destination).
  final bool fitPins;

  /// Tests set this to skip network tiles.
  @visibleForTesting
  static bool debugDisableTiles = false;

  @override
  State<CityMap> createState() => _CityMapState();
}

class _CityMapState extends State<CityMap> with SingleTickerProviderStateMixin {
  AnimationController? _pulse;

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(CityMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulseOrigin != widget.pulseOrigin) _syncPulse();
  }

  void _syncPulse() {
    if (widget.pulseOrigin) {
      _pulse ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1600),
      )..repeat();
    } else {
      _pulse?.dispose();
      _pulse = null;
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final destination = widget.destination;

    final options = MapOptions(
      initialCameraFit: CameraFit.coordinates(
        coordinates: [
          widget.origin,
          ?destination,
          if (widget.fitPins) ...widget.pins.map((pin) => pin.point),
        ],
        padding: widget.padding + const EdgeInsets.all(56),
        maxZoom: 15.5,
      ),
      minZoom: 11,
      maxZoom: 18,
      backgroundColor: scheme.surfaceContainerHighest,
      // Keeps the map on Palmas. `containCenter` (not `contain`) so a wide
      // screen fitting all charging stations is still a valid camera.
      cameraConstraint: CameraConstraint.containCenter(
        bounds: LatLngBounds(
          Palmas.serviceAreaSouthWest,
          Palmas.serviceAreaNorthEast,
        ),
      ),
      interactionOptions: InteractionOptions(
        flags: widget.interactive
            ? InteractiveFlag.all & ~InteractiveFlag.rotate
            : InteractiveFlag.none,
      ),
    );

    return Stack(
      children: [
        FlutterMap(
          key: ValueKey(destination),
          options: options,
          children: [
            if (!CityMap.debugDisableTiles)
              TileLayer(
                urlTemplate: MapTiles.urlTemplate,
                userAgentPackageName: MapTiles.userAgentPackageName,
                maxNativeZoom: 19,
              ),
            if (destination != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [widget.origin, destination],
                    color: scheme.primary,
                    strokeWidth: 5,
                    borderColor: Colors.white,
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                for (final pin in widget.pins)
                  Marker(
                    point: pin.point,
                    width: pin.highlighted ? 52 : 40,
                    height: pin.highlighted ? 52 : 40,
                    child: _PinMarker(pin: pin),
                  ),
                Marker(
                  point: widget.origin,
                  width: 96,
                  height: 96,
                  child: _OriginMarker(pulse: _pulse),
                ),
                if (destination != null)
                  Marker(
                    point: destination,
                    width: 40,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: const _DestinationPin(),
                  ),
              ],
            ),
          ],
        ),
        Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.only(
              top: widget.padding.top + AppSpacing.xs,
              right: AppSpacing.sm,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: 0.85),
                borderRadius: AppRadius.smAll,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs + AppSpacing.xxs,
                  vertical: AppSpacing.xxs,
                ),
                child: Text(
                  MapTiles.attribution,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurface),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OriginMarker extends StatelessWidget {
  const _OriginMarker({required this.pulse});

  final Animation<double>? pulse;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final dot = Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 6)],
      ),
    );
    final animation = pulse;
    if (animation == null) return Center(child: dot);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 20 + 76 * t,
              height: 20 + 76 * t,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.35 * (1 - t)),
              ),
            ),
            child!,
          ],
        );
      },
      child: dot,
    );
  }
}

class _DestinationPin extends StatelessWidget {
  const _DestinationPin();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: scheme.onSurface,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: const Icon(Icons.flag_rounded, size: 16, color: Colors.white),
        ),
        Container(width: 3, height: 14, color: scheme.onSurface),
      ],
    );
  }
}

class _PinMarker extends StatelessWidget {
  const _PinMarker({required this.pin});

  final CityMapPin pin;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final scheme = Theme.of(context).colorScheme;
    final color = pin.highlighted ? scheme.primary : semantic.success;
    final marker = Container(
      key: Key('map_pin_${pin.id}'),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 6)],
      ),
      child: Icon(
        pin.icon,
        color: Colors.white,
        size: pin.highlighted ? 26 : 20,
      ),
    );
    final tappable = pin.onTap == null
        ? marker
        : GestureDetector(onTap: pin.onTap, child: marker);
    final label = pin.label;
    return label == null
        ? tappable
        : Tooltip(
            message: label,
            child: Semantics(
              label: label,
              button: pin.onTap != null,
              child: tappable,
            ),
          );
  }
}
