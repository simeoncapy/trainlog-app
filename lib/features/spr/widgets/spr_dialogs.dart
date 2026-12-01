import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/core/data/models/geolog_note.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_button.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/services/geolog_note_merger.dart';
import 'package:trainlog_app/features/spr/cupertino/spr_dialogs_cupertino.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/widgets/trip_visibility_selector.dart';
import 'package:trainlog_app/widgets/vehicle_energy_selector.dart';

/// Lets the user disambiguate within the rail family (train/metro/rail).
/// Returns null when dismissed. On iOS, an action sheet.
Future<VehicleType?> showRailDisambiguationDialog(BuildContext context) =>
    byDesign(
      context,
      material: () => _showRailDisambiguationMaterial(context),
      cupertino: () => showRailDisambiguationCupertino(context),
    );

Future<VehicleType?> _showRailDisambiguationMaterial(
  BuildContext context,
) async {
  final loc = AppLocalizations.of(context)!;

  return AdaptiveDialog.showCustom<VehicleType>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              loc.prerecorderSelectRailType,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            for (final type in [
              VehicleType.train,
              VehicleType.metro,
              VehicleType.rail,
            ])
              ListTile(
                leading: type.icon(),
                title: Text(type.label(context)),
                onTap: () => AdaptiveDialog.pop(ctx, type),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: AdaptiveButton.build(
                context: ctx,
                type: AdaptiveButtonType.secondary,
                onPressed: () => AdaptiveDialog.pop(ctx, null),
                label: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Full vehicle type picker, used when both selected records have an
/// unknown type. Returns null when dismissed. On iOS, a picker sheet.
Future<VehicleType?> showVehicleTypePickerDialog(BuildContext context) =>
    byDesign(
      context,
      material: () => _showVehicleTypePickerMaterial(context),
      cupertino: () => showVehicleTypePickerCupertino(context),
    );

Future<VehicleType?> _showVehicleTypePickerMaterial(
  BuildContext context,
) async {
  final loc = AppLocalizations.of(context)!;
  VehicleType? selected;

  return AdaptiveDialog.showCustom<VehicleType>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return StatefulBuilder(
        builder: (ctx, setDialogState) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                loc.prerecorderSelectVehicleType,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<VehicleType>(
                decoration: InputDecoration(
                  labelText: loc.addTripTransportationMode,
                  border: const OutlineInputBorder(),
                ),
                initialValue: selected,
                items: VehicleType.values
                    .where(
                      (v) => v != VehicleType.unknown && v != VehicleType.poi,
                    )
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            type.icon(),
                            const SizedBox(width: 8),
                            Text(type.label(context)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setDialogState(() => selected = v),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: AdaptiveButton.build(
                  context: ctx,
                  type: AdaptiveButtonType.primary,
                  onPressed: selected != null
                      ? () => AdaptiveDialog.pop(ctx, selected)
                      : null,
                  label: Text(MaterialLocalizations.of(ctx).okButtonLabel),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: AdaptiveButton.build(
                  context: ctx,
                  type: AdaptiveButtonType.secondary,
                  onPressed: () => AdaptiveDialog.pop(ctx, null),
                  label: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Lets the user pick among several nearby station candidates, or declare
/// the station unknown. Returns null when dismissed (tap outside). On iOS,
/// a picker sheet.
Future<StationChoice?> showStationSelectionDialog(
  BuildContext context,
  List<StationCandidate> stations,
) => byDesign(
  context,
  material: () => _showStationSelectionMaterial(context, stations),
  cupertino: () => showStationSelectionCupertino(context, stations),
);

Future<StationChoice?> _showStationSelectionMaterial(
  BuildContext context,
  List<StationCandidate> stations,
) async {
  final loc = AppLocalizations.of(context)!;
  final settings = context.read<SettingsProvider>();
  final palette = MapColorPaletteHelper.getPalette(settings.mapColorPalette);

  return AdaptiveDialog.showCustom<StationChoice>(
    context: context,
    maxWidth: 500,
    maxHeightFactor: 0.6,
    barrierDismissible: true, // tap outside => null
    builder: (ctx) {
      final theme = Theme.of(ctx); // ok even in Cupertino pages

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              loc.prerecorderSelectStation,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
            child: Text(loc.prerecorderStationsFound(stations.length)),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: stations.length,
              separatorBuilder: (ctx, _) => Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: theme.colorScheme.outline,
              ),
              itemBuilder: (ctx, index) {
                final (name, address, type, distance) = stations[index];
                final typeColor = palette[type] ?? theme.colorScheme.primary;

                return InkWell(
                  onTap: () => AdaptiveDialog.pop(ctx, (name, address, type)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: typeColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: IconTheme(
                              data: const IconThemeData(
                                color: Colors.white,
                                size: 20,
                              ),
                              child: type.icon(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name ?? '',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 12,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    loc.prerecorderAway(
                                      formatNumber(ctx, distance),
                                    ),
                                    style: AppTheme.monoFont.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: AdaptiveButton.build(
                context: ctx,
                type: AdaptiveButtonType.primary,
                onPressed: () =>
                    AdaptiveDialog.pop(ctx, (null, null, VehicleType.unknown)),
                label: Text(loc.prerecorderUnknownStation),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Asks which Geolog of the pair a conflicting note field is taken from
/// (see [GeologNoteMerger.conflicts]). Returns null when dismissed. On iOS,
/// an action sheet.
Future<GeologNoteSide?> showNoteConflictDialog(
  BuildContext context, {
  required GeologNoteConflict conflict,
  required GeologNote departure,
  required GeologNote arrival,
}) {
  final loc = AppLocalizations.of(context)!;
  return byDesign(
    context,
    material: () => _showNoteConflictMaterial(
      context,
      conflict: conflict,
      departure: departure,
      arrival: arrival,
    ),
    cupertino: () => showNoteConflictCupertino(
      context,
      title: noteConflictTitle(conflict, loc),
      departureValue: noteConflictValue(context, conflict, departure),
      arrivalValue: noteConflictValue(context, conflict, arrival),
    ),
  );
}

/// The title of the question on [conflict].
String noteConflictTitle(GeologNoteConflict conflict, AppLocalizations loc) =>
    switch (conflict) {
      GeologNoteConflict.price => loc.geologNoteConflictPriceTitle,
      GeologNoteConflict.energy => loc.geologNoteConflictEnergyTitle,
      GeologNoteConflict.visibility => loc.geologNoteConflictVisibilityTitle,
    };

/// What [note] says for the conflicting field.
String noteConflictValue(
  BuildContext context,
  GeologNoteConflict conflict,
  GeologNote note,
) {
  final loc = AppLocalizations.of(context)!;
  switch (conflict) {
    case GeologNoteConflict.price:
      final price = formatNumber(context, note.price ?? 0);
      return note.currency == null ? price : '$price ${note.currency}';
    case GeologNoteConflict.energy:
      switch (note.energy) {
        case EnergyType.electric:
          return loc.energyElectric;
        case EnergyType.thermic:
          return loc.energyThermic;
        case EnergyType.auto:
        case null:
          return loc.auto;
      }
    case GeologNoteConflict.visibility:
      return (note.visibility ?? TripVisibility.private).label(loc);
  }
}

Future<GeologNoteSide?> _showNoteConflictMaterial(
  BuildContext context, {
  required GeologNoteConflict conflict,
  required GeologNote departure,
  required GeologNote arrival,
}) async {
  final loc = AppLocalizations.of(context)!;

  final String title;
  String valueOf(GeologNote note) {
    switch (conflict) {
      case GeologNoteConflict.price:
        final price = formatNumber(context, note.price ?? 0);
        return note.currency == null ? price : '$price ${note.currency}';
      case GeologNoteConflict.energy:
        switch (note.energy) {
          case EnergyType.electric:
            return loc.energyElectric;
          case EnergyType.thermic:
            return loc.energyThermic;
          case EnergyType.auto:
          case null:
            return loc.auto;
        }
      case GeologNoteConflict.visibility:
        return (note.visibility ?? TripVisibility.private).label(loc);
    }
  }

  switch (conflict) {
    case GeologNoteConflict.price:
      title = loc.geologNoteConflictPriceTitle;
    case GeologNoteConflict.energy:
      title = loc.geologNoteConflictEnergyTitle;
    case GeologNoteConflict.visibility:
      title = loc.geologNoteConflictVisibilityTitle;
  }

  return AdaptiveDialog.showCustom<GeologNoteSide>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final theme = Theme.of(ctx);

      Widget option(
        GeologNoteSide side,
        String label,
        String value,
        Color markerColour,
      ) {
        return ListTile(
          leading: Text(
            side == GeologNoteSide.departure
                ? loc.departureSingleCharacter
                : loc.arrivalSingleCharacter,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: markerColour,
            ),
          ),
          title: Text(label),
          subtitle: Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: () => AdaptiveDialog.pop(ctx, side),
        );
      }

      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(loc.geologNoteConflictMessage, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            option(
              GeologNoteSide.departure,
              loc.addTripDeparture,
              valueOf(departure),
              Colors.green,
            ),
            option(
              GeologNoteSide.arrival,
              loc.addTripArrival,
              valueOf(arrival),
              Colors.red,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: AdaptiveButton.build(
                context: ctx,
                type: AdaptiveButtonType.secondary,
                onPressed: () => AdaptiveDialog.pop(ctx, null),
                label: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
              ),
            ),
          ],
        ),
      );
    },
  );
}
