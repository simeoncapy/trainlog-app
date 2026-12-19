import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/data/models/location_search_result.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/map/cupertino/map_cupertino_view.dart';
import 'package:trainlog_app/features/map/filter/map_filter_sheet.dart';
import 'package:trainlog_app/features/map/location_category_icons.dart';
import 'package:trainlog_app/features/map/map_location_source.dart';
import 'package:trainlog_app/features/map/map_page_controller.dart';
import 'package:trainlog_app/features/map/material/map_material_view.dart';
import 'package:trainlog_app/features/trips_add/open_add_trip_wizard.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

/// What the map page views can ask the page for.
class MapPageActions {
  const MapPageActions({
    required this.mapController,
    required this.rotation,
    required this.openFilter,
    required this.resetOrientation,
  });

  /// The flutter_map camera, owned by the page.
  final MapController mapController;

  /// Map rotation in degrees, for the compass.
  final ValueNotifier<double> rotation;

  /// Opens the map filter sheet.
  final VoidCallback openFilter;

  /// Turns the map back to north up.
  final VoidCallback resetOrientation;
}

/// Map page entry: holds the [MapPageController] and the map's camera,
/// shows the loading animation while the trips' paths load, hands the shell
/// the "New trip" action, then picks the Material or iOS view.
class MapPage extends StatefulWidget {
  /// Android: show the "New trip" FAB with its label (extended FAB) or as a
  /// plain round + button. iOS always shows a round + in the tab bar.
  static const bool newTripFabShowsLabel = true;

  final SetPrimaryActions onPrimaryActionsReady;

  const MapPage({super.key, required this.onPrimaryActionsReady});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  final MapController _mapController = MapController();
  final ValueNotifier<double> _rotation = ValueNotifier(0.0);
  late final MapPageController _controller;
  late final PolylineProvider _polylines;
  late final StreamSubscription<MapCameraRequest> _cameraSub;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final settings = context.read<SettingsProvider>();
    _controller = MapPageController(
      location: DeviceMapLocationSource(settings),
      search: _searchPlaces,
    );
    _cameraSub = _controller.cameraRequests.listen(_moveCamera);
    _controller.start();

    _polylines = context.read<PolylineProvider>();
    _polylines.addListener(_onPolylinesChanged);

    // kick loading once providers exist
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PolylineProvider>().ensureLoaded();
      widget.onPrimaryActionsReady([_newTripAction()]);
    });
  }

  @override
  void dispose() {
    _polylines.removeListener(_onPolylinesChanged);
    _cameraSub.cancel();
    _controller.dispose();
    _rotation.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.resume();
    } else if (state == AppLifecycleState.paused) {
      _controller.pause();
    }
  }

  /// The paths reload: the views go away for the loading animation, and the
  /// place search with them. Close it in the controller too, or it would
  /// come back open, empty, with the previous results.
  void _onPolylinesChanged() {
    if (_polylines.isLoading) _controller.closeSearch();
  }

  /// Searches around what the map shows, in the app's language.
  Future<List<LocationSearchResult>> _searchPlaces(String query) {
    return context.read<TrainlogProvider>().searchLocation(
      query,
      visibleBounds: _mapController.camera.visibleBounds,
      languageCode: context.read<SettingsProvider>().locale.languageCode,
    );
  }

  void _moveCamera(MapCameraRequest request) {
    switch (request) {
      case MapCameraMove(:final point, :final zoom):
        _mapController.move(point, zoom);
      case MapCameraShowPlace(:final place):
        final extent = place.extent;
        if (extent != null &&
            extent.north > extent.south &&
            extent.east > extent.west) {
          _mapController.fitCamera(
            CameraFit.bounds(
              bounds: extent,
              padding: const EdgeInsets.all(48),
              maxZoom: 17,
            ),
          );
        } else {
          _mapController.move(place.point, place.category.focusZoom);
        }
    }
  }

  void _resetOrientation() {
    _mapController.rotate(0);
    _rotation.value = 0;
  }

  void _openFilter() {
    showAdaptiveContentSheet<void>(
      context: context,
      useRootNavigator: true,
      materialBackgroundColor: Colors.transparent,
      appleHeaderBesideGrabber: true,
      builder: (sheetContext) =>
          MapFilterSheet(onClose: () => Navigator.of(sheetContext).pop()),
    );
  }

  AppPrimaryAction _newTripAction() {
    final loc = AppLocalizations.of(context)!;
    return AppPrimaryAction(
      icon: AdaptiveIcons.add,
      tooltip: loc.tripsAddButton,
      label: MapPage.newTripFabShowsLabel ? loc.tripsAddButton : null,
      onPressed: () => openAddTripWizard(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final appLocalizations = AppLocalizations.of(context)!;
    final isLoading = context.select((PolylineProvider p) => p.isLoading);
    // Only cue the very first load: once paths are on the map, a reload
    // (e.g. after resuming from the background) keeps the existing paths
    // visible and must not flash the loading pill again.
    final hasPolylines = context
        .select((PolylineProvider p) => p.polylines.isNotEmpty);

    // No "New trip" button while the paths load.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onPrimaryActionsReady(isLoading ? const [] : [_newTripAction()]);
    });

    final actions = MapPageActions(
      mapController: _mapController,
      rotation: _rotation,
      openFilter: _openFilter,
      resetOrientation: _resetOrientation,
    );

    // The map is always shown and interactive; the paths fade in as soon as
    // they are ready. A non-blocking pill at the top is the only loading cue,
    // instead of covering the map with a full-screen loader.
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Stack(
        children: [
          Positioned.fill(
            child: PlatformView(
              material: (_) => MapMaterialView(actions: actions),
              cupertino: (_) => MapCupertinoView(actions: actions),
            ),
          ),
          if (isLoading && !hasPolylines)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      appLocalizations.tripPathLoading,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
