import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:trainlog_app/widgets/osm_mark.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';

/// iOS route step: one map for both ends, framing the departure and the
/// arrival, joined by a dotted line as the crow flies. Not interactive:
/// the points are changed through the rows above it.
class RouteOverviewMap extends StatelessWidget {
  const RouteOverviewMap({
    super.key,
    required this.departure,
    required this.arrival,
    required this.colour,
    required this.emptyMessage,
    this.height = 190,
  });

  final LatLng? departure;
  final LatLng? arrival;
  final Color colour;
  final String emptyMessage;
  final double height;

  @override
  Widget build(BuildContext context) {
    final points = [?departure, ?arrival];
    final Widget content;
    if (points.isEmpty) {
      content = ColoredBox(
        color: CupertinoColors.systemGrey6.resolveFrom(context),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              emptyMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      );
    } else {
      content = FlutterMap(
        // A new map when the points change, so the camera fits them again.
        key: ValueKey('$departure|$arrival'),
        options: MapOptions(
          initialCenter: points.first,
          initialZoom: 13,
          initialCameraFit: points.length == 2 && points[0] != points[1]
              ? CameraFit.coordinates(
                  coordinates: points,
                  padding: const EdgeInsets.all(36),
                  maxZoom: 15,
                )
              : null,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.none,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'me.trainlog.app',
            errorTileCallback: (tile, error, stackTrace) {},
          ),
          if (points.length == 2)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: points,
                  color: colour,
                  strokeWidth: 4,
                  pattern: const StrokePattern.dotted(),
                ),
              ],
            ),
          MarkerLayer(
            markers: [
              if (departure != null)
                Marker(
                  point: departure!,
                  width: _Pin.size,
                  height: _Pin.size,
                  child: _Pin(colour: colour, filled: false),
                ),
              if (arrival != null)
                Marker(
                  point: arrival!,
                  width: _Pin.size,
                  height: _Pin.size,
                  child: _Pin(colour: colour, filled: true),
                ),
            ],
          ),
        ],
      );
    }
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(child: content),
          if (points.isNotEmpty)
            const OsmMark(isCompact: true, alignment: Alignment.bottomRight),
        ],
      ),
    );
  }
}

/// An end's marker on the map: the route step's marker on a white rounded
/// square, so it reads on any tile.
class _Pin extends StatelessWidget {
  const _Pin({required this.colour, required this.filled});

  final Color colour;
  final bool filled;

  static const double size = 20;
  static const double _markerSize = 14;

  /// Nested corners: the white square's radius is the marker's radius plus
  /// the white margin around it, so both curves share one centre.
  static const double _radius =
      RouteEndpointMarker.radiusFactor * _markerSize + (size - _markerSize) / 2;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CupertinoColors.white,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.black.withValues(alpha: 0.25),
            blurRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: RouteEndpointMarker(
          colour: colour,
          filled: filled,
          size: _markerSize,
        ),
      ),
    );
  }
}
