import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/widgets/osm_mark.dart';

/// A point placed by hand: its name and position.
typedef PlacedPoint = ({String name, double lat, double long});

/// iOS route step, manual entry: a full-screen map with a pin fixed at its
/// centre; the user moves the map under it, names the place in the glass
/// panel at the bottom (above the keyboard) and confirms. Resolves to the
/// point, or null on ✕.
Future<PlacedPoint?> showGlassMapPicker(
  BuildContext context, {
  required String title,
  required String namePlaceholder,
  required String nameLabel,
  required String confirmLabel,
  required Color pinColour,
  LatLng? initial,
  String initialName = '',
}) {
  return Navigator.of(context, rootNavigator: true).push<PlacedPoint>(
    CupertinoPageRoute(
      fullscreenDialog: true,
      builder: (_) => _GlassMapPicker(
        title: title,
        namePlaceholder: namePlaceholder,
        nameLabel: nameLabel,
        confirmLabel: confirmLabel,
        pinColour: pinColour,
        initial: initial,
        initialName: initialName,
      ),
    ),
  );
}

class _GlassMapPicker extends StatefulWidget {
  const _GlassMapPicker({
    required this.title,
    required this.namePlaceholder,
    required this.nameLabel,
    required this.confirmLabel,
    required this.pinColour,
    required this.initial,
    required this.initialName,
  });

  final String title;
  final String namePlaceholder;
  final String nameLabel;
  final String confirmLabel;
  final Color pinColour;
  final LatLng? initial;
  final String initialName;

  @override
  State<_GlassMapPicker> createState() => _GlassMapPickerState();
}

class _GlassMapPickerState extends State<_GlassMapPicker> {
  late final _name = TextEditingController(text: widget.initialName);
  late LatLng _centre = widget.initial ?? const LatLng(48.8566, 2.3522);

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _confirm() {
    Navigator.of(context).pop<PlacedPoint>((
      name: _name.text.trim(),
      lat: _centre.latitude,
      long: _centre.longitude,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final bottom = (keyboard > 0 ? keyboard : media.padding.bottom) + 8;
    final text = Theme.of(context).textTheme;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return CupertinoPageScaffold(
      resizeToAvoidBottomInset: false,
      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _centre,
                initialZoom: widget.initial == null ? 5 : 16,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onPositionChanged: (camera, _) =>
                    setState(() => _centre = camera.center),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'me.trainlog.app',
                  errorTileCallback: (tile, error, stackTrace) {},
                ),
              ],
            ),
          ),
          // The pin's tip on the map's centre.
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -22),
                child: Icon(
                  CupertinoIcons.map_pin,
                  size: 44,
                  color: widget.pinColour,
                ),
              ),
            ),
          ),
          Positioned(
            top: media.padding.top + 8,
            left: 16,
            right: 16,
            child: Row(
              children: [
                GlassIconButton(
                  key: const ValueKey('map-picker-close'),
                  icon: CupertinoIcons.xmark,
                  iconSize: 18,
                  tooltip: MaterialLocalizations.of(context).closeButtonLabel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Center(
                    child: LiquidGlass(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      child: Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.displayFont.copyWith(
                          fontSize: text.titleSmall?.fontSize,
                          color: label,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 56),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottom,
            child: LiquidGlass(
              borderRadius: BorderRadius.circular(30),
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppGroupedSection(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Text(
                              widget.nameLabel,
                              style: text.bodyLarge?.copyWith(
                                color: secondary,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                          Expanded(
                            child: CupertinoTextField.borderless(
                              key: const ValueKey('map-picker-name'),
                              controller: _name,
                              placeholder: widget.namePlaceholder,
                              textCapitalization: TextCapitalization.words,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 13,
                              ),
                              style: text.bodyLarge?.copyWith(
                                color: label,
                                letterSpacing: 0,
                              ),
                              onSubmitted: (_) {
                                if (_name.text.trim().isNotEmpty) _confirm();
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final v in [_centre.latitude, _centre.longitude])
                          Text(
                            v.toStringAsFixed(5),
                            style: AppTheme.monoFont.copyWith(
                              fontSize: text.bodyMedium?.fontSize,
                              color: secondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  GlassPrimaryButton(
                    key: const ValueKey('map-picker-confirm'),
                    label: widget.confirmLabel,
                    icon: CupertinoIcons.checkmark,
                    filled: false,
                    onPressed: _name.text.trim().isEmpty ? null : _confirm,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: media.padding.top + 60,
            child: const OsmMark(
              isCompact: true,
              alignment: Alignment.topRight,
            ),
          ),
        ],
      ),
    );
  }
}
