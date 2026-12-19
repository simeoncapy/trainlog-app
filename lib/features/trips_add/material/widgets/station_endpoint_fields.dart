import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/trips_add/material/widgets/full_screen_search_overlay.dart';
import 'package:trainlog_app/features/trips_add/route_step_controller.dart';

/// Departure/arrival station fields of the "Add Trip" route step.
///
/// Renders the middle rows of an endpoint card as grouped-card line items in
/// the style of the details step tiles: leading icon (tinted with the
/// primary colour once the row has a value), uppercase micro-label and a
/// borderless value underneath. In by-name mode that is a tappable row
/// opening the full-screen suggestion overlay, with the resolved address as
/// plain text below; in manual mode a free-text name row and a divided
/// double cell with the monospaced latitude / longitude inputs. The parent
/// card draws the hairline dividers around this widget. Unlike the
/// deprecated StationFieldsSwitcher, the mode
/// toggle UI lives in the parent (an AppStepsTabBar in the block header),
/// which calls [StationEndpointFieldsState.setMode] through a [GlobalKey];
/// the mode-switching behaviour itself is identical to the old widget.
///
/// What the end holds in each mode is in [end], and the station search in
/// [route]; this widget only keeps the text of its fields.
class StationEndpointFields extends StatefulWidget {
  const StationEndpointFields({
    super.key,

    required this.route,
    required this.end,
    required this.vehicleType,
    required this.addressDefaultText,
    required this.manualNameFieldHint,
  });

  /// The step's controller: the station search.
  final RouteStepController route;

  /// The end these fields edit.
  final RouteEndpointController end;

  final VehicleType vehicleType;

  final String addressDefaultText;
  final String manualNameFieldHint;

  @override
  State<StationEndpointFields> createState() => StationEndpointFieldsState();
}

class StationEndpointFieldsState extends State<StationEndpointFields> {
  late final TextEditingController _latCtl = TextEditingController();
  late final TextEditingController _longCtl = TextEditingController();
  late final TextEditingController _manualNameCtl = TextEditingController();

  RouteEndpointController get _end => widget.end;

  int _direction = -1;

  OverlayEntry? _overlayEntry;
  final TextEditingController _searchCtl = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  /// The end is being changed by these fields: what they show is already
  /// what it holds.
  bool _updatingFromSelf = false;

  /// Borderless collapsed decoration for inputs living inside a card line
  /// item, matching the details step tiles.
  InputDecoration _lineItemDecoration({String? hint}) {
    return InputDecoration(
      isCollapsed: true,
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      hintText: hint,
    );
  }

  /// Uppercase micro-label above a value, matching the line-item labels of
  /// the other wizard steps.
  Widget _fieldLabel(String text) {
    final theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }

  /// Leading icon colour: primary once the field has a value, muted
  /// otherwise — same behaviour as the detail and ticket line items.
  Color _iconColour(ThemeData theme, bool hasValue) {
    return hasValue
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
  }

  // ------------------------------
  // INIT: restore values properly
  // ------------------------------
  @override
  void initState() {
    super.initState();
    _syncManualFields();
    _end.addListener(_onEndChanged);
    widget.route.addListener(_onSearchChanged);
  }

  @override
  void didUpdateWidget(covariant StationEndpointFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.end != widget.end) {
      oldWidget.end.removeListener(_onEndChanged);
      widget.end.addListener(_onEndChanged);
      _syncManualFields();
    }
    if (oldWidget.route != widget.route) {
      oldWidget.route.removeListener(_onSearchChanged);
      widget.route.addListener(_onSearchChanged);
    }
  }

  /// The manual fields show the point placed by hand, or their blank
  /// values (no name, 0.0, 0.0) while the end is found by name.
  ///
  /// A field already showing the value is left alone: the map reports the
  /// position it was just given, which must not rewrite a number being
  /// typed ("46." into "46.0").
  void _syncManualFields() {
    final point = _end.manual ? _end.current : null;
    final name = point?.name ?? '';
    if (_manualNameCtl.text != name) _manualNameCtl.text = name;
    _syncCoordinate(_latCtl, point?.lat);
    _syncCoordinate(_longCtl, point?.long);
  }

  void _syncCoordinate(TextEditingController field, double? value) {
    final shown = value ?? 0.0;
    if (double.tryParse(field.text) != shown) field.text = shown.toString();
  }

  /// The end changed: from these fields (nothing to copy back), or from
  /// elsewhere (a swap, a reset, the marker moved on the map).
  void _onEndChanged() {
    if (!mounted) return;
    if (!_updatingFromSelf) _syncManualFields();
    setState(() {});
  }

  void _onSearchChanged() => _overlayEntry?.markNeedsBuild();

  /// Runs a change these fields make to the end.
  void _edit(VoidCallback change) {
    _updatingFromSelf = true;
    try {
      change();
    } finally {
      _updatingFromSelf = false;
    }
  }

  @override
  void dispose() {
    _end.removeListener(_onEndChanged);
    widget.route.removeListener(_onSearchChanged);
    _overlayEntry?.remove();
    _overlayEntry = null;
    _latCtl.dispose();
    _longCtl.dispose();
    _manualNameCtl.dispose();
    _searchCtl.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // ------------------------------
  // Toggle mode (same behaviour as the deprecated widget's _toggleMode,
  // but invoked from the parent's tab bar instead of an inline button)
  // ------------------------------
  bool get geoMode => _end.manual;

  void setMode(bool manual) {
    if (manual == _end.manual) return;
    _direction = manual ? -1 : 1;
    _edit(() => _end.setManual(manual));
  }

  /// The coordinates typed by hand.
  void _coordinatesChanged() => _edit(
    () => _end.setManualCoordinates(lat: _latCtl.text, long: _longCtl.text),
  );

  // ------------------------------
  // Search overlay
  // ------------------------------
  OverlayEntry _buildOverlay() {
    final loc = AppLocalizations.of(context)!;

    return OverlayEntry(
      builder: (context) {
        return FullScreenSearchOverlay<StationInfo>(
          controller: _searchCtl,
          focusNode: _searchFocusNode,
          items: widget.route.stationResults,
          isLoading: widget.route.isSearchingStations,
          hintText: loc.searchStationHint(widget.vehicleType.toString()),

          onChanged: (query) =>
              widget.route.searchStations(query, widget.vehicleType),

          itemBuilder: (context, station) {
            final (name, displayName, coords, address, isManual) = station;
            final theme = Theme.of(context);
            return ListTile(
              tileColor: isManual ? Colors.red.withValues(alpha: 0.1) : null,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.place_outlined,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              title: Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: isManual ? Text(loc.manual, style: const TextStyle(color: Colors.red)) :
              address.isEmpty
                  ? null
                  : Text(
                      address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
              // trailing: isManual
              //     ? Text(loc.manual, style: const TextStyle(color: Colors.red))
              //     : null,
            );
          },

          onSelected: (station) {
            _selectStation(station);
            _closeOverlay();
          },

          onClose: _closeOverlay,
        );
      },
    );
  }

  void _openOverlay() {
    if (_overlayEntry != null) return;

    _overlayEntry = _buildOverlay();
    Overlay.of(context).insert(_overlayEntry!);

    _searchCtl.clear();
    widget.route.clearStationSearch();

    Future.microtask(() => _searchFocusNode.requestFocus());
  }

  void _closeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _searchFocusNode.unfocus();
    widget.route.clearStationSearch();
    setState(() {});
  }

  // ------------------------------
  // Select station
  // ------------------------------
  void _selectStation(StationInfo station) {
    final (name, displayName, coords, address, isManual) = station;

    _edit(
      () => _end.pickStation(
        name: name,
        displayName: displayName,
        lat: coords.latitude,
        long: coords.longitude,
        address: isManual ? AppLocalizations.of(context)!.manual : address,
      ),
    );
  }

  // ------------------------------
  // Line-item building blocks (details step tile style)
  // ------------------------------

  /// One card line item: leading icon, uppercase label and the value widget
  /// underneath. Optionally tappable across the whole row.
  Widget _lineItem({
    required IconData icon,
    required bool hasValue,
    required String label,
    required Widget child,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _iconColour(theme, hasValue)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel(label),
                const SizedBox(height: 4),
                child,
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }

  /// One half of the LAT/LONG double cell: uppercase label above a
  /// borderless monospaced coordinate input.
  Widget _coordCell(String label, TextEditingController controller) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller,
            style: AppTheme.monoFont.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _lineItemDecoration(),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*$')),
            ],
            onChanged: (_) => _coordinatesChanged(),
          ),
        ],
      ),
    );
  }

  // ------------------------------
  // Build UI
  // ------------------------------
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    // ---------------- BY NAME MODE ------------------
    final stationName = _end.manual ? '' : _end.current.name;
    final address = _end.manual ? '' : _end.current.address;
    final hasStation = stationName.isNotEmpty;
    final nameMode = Column(
      key: const ValueKey('name-mode'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tappable station row opening the search overlay.
        _lineItem(
          icon: Icons.search,
          hasValue: hasStation,
          label: loc.nameField,
          onTap: _openOverlay,
          child: Text(
            hasStation
                ? stationName
                : loc.searchStationHint(widget.vehicleType.name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: valueStyle?.copyWith(
              color: hasStation
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        // Resolved address: plain annotation text, aligned with the value
        // column, clearly not a field.
        Padding(
          padding: const EdgeInsets.fromLTRB(46, 0, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.place_outlined,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  address.isEmpty ? widget.addressDefaultText : address,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    // ---------------- MANUAL MODE ------------------
    final geoMode = Column(
      key: const ValueKey('geo-mode'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _lineItem(
          icon: Icons.label_outline,
          hasValue: _manualNameCtl.text.isNotEmpty,
          label: loc.nameField,
          child: TextFormField(
            controller: _manualNameCtl,
            style: valueStyle,
            decoration: _lineItemDecoration(hint: widget.manualNameFieldHint),
            onChanged: (value) => _edit(() => _end.setManualName(value)),
          ),
        ),
        Divider(height: 1, color: theme.dividerColor),
        // LAT/LONG double cell. The separator is layered behind the row so
        // it always spans the row's natural height (IntrinsicHeight would
        // let the text fields inflate the cells instead).
        Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _coordCell(loc.addTripLatitudeShort, _latCtl),
                ),
                Expanded(
                  child: _coordCell(loc.addTripLongitudeShort, _longCtl),
                ),
              ],
            ),
            Positioned.fill(
              child: Center(
                child: Container(width: 1, color: theme.dividerColor),
              ),
            ),
          ],
        ),
      ],
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween(
            begin: Offset(_direction * 0.15, 0),
            end: Offset.zero,
          ).animate(animation),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      child: _end.manual ? geoMode : nameMode,
    );
  }
}
