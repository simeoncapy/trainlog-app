import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/widgets/glass_map_picker.dart';
import 'package:trainlog_app/features/trips_add/cupertino/widgets/glass_search_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/widgets/route_overview_map.dart';
import 'package:trainlog_app/features/trips_add/route_step_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/utils/debounced_search.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';

/// Departure and arrival, iOS, as the directions of Apple Maps: one inset
/// group with the two ends (their marker, "Departure" / "Arrival" as a
/// caption, the station), joined by a dotted line, with a round glass swap
/// button at the trailing edge; one map below showing both points.
///
/// A row opens the glass search above the keyboard; its first row, "Place
/// on the map", opens a full-screen map to place the point by hand (the
/// former "Manual" mode).
class RouteStepCupertino extends StatefulWidget {
  const RouteStepCupertino({super.key});

  @override
  State<RouteStepCupertino> createState() => _RouteStepCupertinoState();
}

/// What the station search resolves to: a station, or "place on the map".
sealed class _Pick {
  const _Pick();
}

class _StationPick extends _Pick {
  const _StationPick(this.station);
  final StationInfo station;
}

class _PlaceOnMap extends _Pick {
  const _PlaceOnMap();
}

class _RouteStepCupertinoState extends State<RouteStepCupertino> {
  late final TripFormModel _model;
  late final RouteEndpointController _departure;
  late final RouteEndpointController _arrival;
  final _stationSearch = DebouncedSearch<_Pick>();

  @override
  void initState() {
    super.initState();
    _model = context.read<TripFormModel>();
    _departure = RouteEndpointController(model: _model, isDeparture: true);
    _arrival = RouteEndpointController(model: _model, isDeparture: false);
  }

  @override
  void dispose() {
    _stationSearch.dispose();
    _departure.dispose();
    _arrival.dispose();
    super.dispose();
  }

  void _swap() {
    HapticFeedback.selectionClick();
    _model.switchDepartureArrival();
    _departure.reload();
    _arrival.reload();
  }

  /// Station search with the same pause as on Android, so typing does not
  /// send one request per letter. A search that fails, or that a newer one
  /// replaces, finds nothing rather than leaving the spinner turning.
  Future<List<_Pick>> _searchStations(String query, VehicleType vehicle) {
    if (query.trim().isEmpty) {
      _stationSearch.cancel();
      return Future.value(const []);
    }
    final trainlog = context.read<TrainlogProvider>();
    return _stationSearch.run(() async {
      final stations = await trainlog.fetchStations(query, vehicle);
      return [for (final s in stations) _StationPick(s)];
    });
  }

  Future<void> _edit(
    RouteEndpointController end,
    VehicleType vehicle,
    Color colour,
  ) async {
    final loc = AppLocalizations.of(context)!;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final red = CupertinoColors.systemRed.resolveFrom(context);
    final picked = await showGlassSearchPage<_Pick>(
      context,
      placeholder: loc.searchStationHint(vehicle.name),
      search: (q) => _searchStations(q, vehicle),
      title: (p) => switch (p) {
        _StationPick(:final station) => station.$2,
        _PlaceOnMap() => loc.addTripPlaceOnMap,
      },
      subtitle: (p) => switch (p) {
        _StationPick(:final station) =>
          station.$5 ? loc.manual : (station.$4.isEmpty ? null : station.$4),
        _PlaceOnMap() => null,
      },
      leading: (p) => switch (p) {
        _StationPick(:final station) => Icon(
          station.$5 ? CupertinoIcons.pencil : CupertinoIcons.location_solid,
          color: station.$5 ? red : secondary,
        ),
        _PlaceOnMap() => const SizedBox.shrink(),
      },
      extraRow: GlassSearchExtraRow<_Pick>(
        label: (_) => loc.addTripPlaceOnMap,
        icon: CupertinoIcons.map_pin_ellipse,
        value: (_) => const _PlaceOnMap(),
      ),
      // Return only closes the keyboard: a station is picked by a tap.
      pickOnSubmit: false,
    );
    if (!mounted || picked == null) return;
    switch (picked) {
      case _StationPick(:final station):
        final (name, displayName, coords, address, isManual) = station;
        end.pickStation(
          name: name,
          displayName: displayName,
          lat: coords.latitude,
          long: coords.longitude,
          address: isManual ? loc.manual : address,
        );
      case _PlaceOnMap():
        await _placeOnMap(end, vehicle, colour);
    }
  }

  /// A point placed on the map, or null when the end has none yet.
  static LatLng? _pointOf(EndpointDraft d) {
    final lat = d.lat, long = d.long;
    if (lat == null || long == null || d.name.isEmpty) return null;
    return LatLng(lat, long);
  }

  Future<void> _placeOnMap(
    RouteEndpointController end,
    VehicleType vehicle,
    Color colour,
  ) async {
    final loc = AppLocalizations.of(context)!;
    final other = end.isDeparture ? _arrival : _departure;
    final point = await showGlassMapPicker(
      context,
      title: end.isDeparture
          ? loc.addTripPlaceDeparture
          : loc.addTripPlaceArrival,
      nameLabel: loc.nameField,
      namePlaceholder: loc.manualNameStation(vehicle.name),
      confirmLabel: loc.addTripConfirmPoint,
      pinColour: colour,
      // Start where this end is, else near the other one.
      initial: _pointOf(end.current) ?? _pointOf(other.current),
      initialName: end.manual ? end.current.name : '',
    );
    if (point == null) return;
    end.placeManually(name: point.name, lat: point.lat, long: point.long);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final vehicle = context.select<TripFormModel, VehicleType>(
      (m) => m.vehicleType ?? VehicleType.train,
    );
    final palette = MapColorPaletteHelper.getPalette(
      context.select<SettingsProvider, MapColorPalette>(
        (s) => s.mapColorPalette,
      ),
    );
    final colour = palette[vehicle] ?? AppColors.amber;

    return ListenableBuilder(
      listenable: Listenable.merge([_departure, _arrival, _model]),
      builder: (context, _) {
        final missing = _departure.hasError
            ? _departure
            : (_arrival.hasError ? _arrival : null);
        return AddTripStepPage(
          title: loc.addTripRouteTitle,
          subtitle: loc.addTripRouteSubtitle,
          children: [
            Stack(
              children: [
                GlassFormGroup(
                  separatorIndent: _EndRow.textIndent,
                  children: [
                    _EndRow(
                      key: const ValueKey('station-row-dep'),
                      end: _departure,
                      vehicle: vehicle,
                      colour: colour,
                      onTap: () => _edit(_departure, vehicle, colour),
                    ),
                    _EndRow(
                      key: const ValueKey('station-row-arr'),
                      end: _arrival,
                      vehicle: vehicle,
                      colour: colour,
                      onTap: () => _edit(_arrival, vehicle, colour),
                    ),
                  ],
                ),
                // The dotted line from one marker to the other.
                PositionedDirectional(
                  start: _EndRow.markerStart + _EndRow.markerSize / 2 - 1,
                  top: _EndRow.height / 2 + _EndRow.markerSize / 2 + 5,
                  height: _EndRow.height - _EndRow.markerSize - 10,
                  child: IgnorePointer(
                    child: _DottedLine(
                      colour: CupertinoColors.systemGrey2.resolveFrom(context),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 12,
                  top: _EndRow.height - 20,
                  child: GlassIconButton(
                    key: const ValueKey('route-swap'),
                    icon: CupertinoIcons.arrow_up_arrow_down,
                    size: 40,
                    iconSize: 17,
                    tooltip: loc.addTripSwapTooltip,
                    onPressed: _swap,
                  ),
                ),
              ],
            ),
            if (missing != null)
              AddTripFootnote(
                loc.enterStation(
                  missing.isDeparture ? 'departure' : 'arrival',
                  vehicle.name,
                ),
                color: CupertinoColors.systemRed.resolveFrom(context),
              ),
            const SizedBox(height: 20),
            ClipRSuperellipse(
              borderRadius: const BorderRadius.all(
                Radius.circular(GlassFormGroup.radius),
              ),
              child: RouteOverviewMap(
                departure: _pointOf(_departure.current),
                arrival: _pointOf(_arrival.current),
                colour: colour,
                emptyMessage: loc.enterStation('departure', vehicle.name),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One end in the group: its marker, "Departure" / "Arrival" as a caption,
/// the station (or the search placeholder), and under it the address, or
/// "Placed on the map" with the coordinates of a point placed by hand.
class _EndRow extends StatefulWidget {
  const _EndRow({
    super.key,
    required this.end,
    required this.vehicle,
    required this.colour,
    required this.onTap,
  });

  final RouteEndpointController end;
  final VehicleType vehicle;
  final Color colour;
  final VoidCallback onTap;

  static const double height = 72;
  static const double markerStart = 18;
  static const double markerSize = 14;

  /// Where the text starts: after the marker.
  static const double textIndent = markerStart + markerSize + 14;

  @override
  State<_EndRow> createState() => _EndRowState();
}

class _EndRowState extends State<_EndRow> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final end = widget.end;
    final d = end.current;
    final hasStation = d.name.isNotEmpty;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final detail = !hasStation
        ? null
        : end.manual
        ? '${loc.addTripPlacedOnMap} · '
              '${d.lat?.toStringAsFixed(4)}, ${d.long?.toStringAsFixed(4)}'
        : (d.address.isEmpty ? null : d.address);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: _pressed ? 0 : 250),
        color: _pressed
            ? CupertinoColors.systemGrey4.resolveFrom(context)
            : CupertinoColors.systemGrey4.resolveFrom(context).withAlpha(0),
        height: _EndRow.height,
        // The swap button sits over the trailing edge.
        padding: const EdgeInsetsDirectional.only(
          start: _EndRow.markerStart,
          end: 64,
        ),
        child: Row(
          children: [
            RouteEndpointMarker(
              colour: widget.colour,
              filled: !end.isDeparture,
              size: _EndRow.markerSize,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    end.isDeparture ? loc.addTripDeparture : loc.addTripArrival,
                    style: text.labelMedium?.copyWith(
                      color: end.hasError
                          ? CupertinoColors.systemRed.resolveFrom(context)
                          : secondary,
                      letterSpacing: 0,
                    ),
                  ),
                  Text(
                    hasStation
                        ? d.name
                        : loc.searchStationHint(widget.vehicle.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: hasStation ? FontWeight.w600 : null,
                      color: hasStation
                          ? CupertinoColors.label.resolveFrom(context)
                          : CupertinoColors.placeholderText.resolveFrom(
                              context,
                            ),
                      letterSpacing: 0,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: secondary,
                        letterSpacing: 0,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A vertical dotted line filling its height.
class _DottedLine extends StatelessWidget {
  const _DottedLine({required this.colour});

  final Color colour;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxHeight / 6).floor().clamp(2, 40);
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < count; i++)
              Container(
                width: 2,
                height: 2,
                decoration: BoxDecoration(
                  color: colour,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        );
      },
    );
  }
}
