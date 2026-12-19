import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';
import 'package:trainlog_app/core/services/geolog_note_merger.dart';
import 'package:trainlog_app/features/spr/cupertino/spr_vehicle_tile.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/bottom_sheet_picker.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

// The Geolog page's questions on iOS: the choices among stations or
// vehicles are a picker sheet (half height, growing to full height), the
// short questions an action sheet.

/// Train, metro or rail, as an action sheet. Null when cancelled.
Future<VehicleType?> showRailDisambiguationCupertino(
  BuildContext context,
) async {
  final loc = AppLocalizations.of(context)!;
  final result = await AdaptiveDialog.show(
    context: context,
    title: loc.prerecorderSelectRailType,
    message: '',
    useActionSheetOnIOS: true,
    barrierDismissible: true,
    actions: [
      AdaptiveDialogAction(
        label: VehicleType.train.label(context),
        result: AdaptiveDialogResult.primary,
      ),
      AdaptiveDialogAction(
        label: VehicleType.metro.label(context),
        result: AdaptiveDialogResult.secondary,
      ),
      AdaptiveDialogAction(
        label: VehicleType.rail.label(context),
        result: AdaptiveDialogResult.neutral,
      ),
      AdaptiveDialogAction.cancel(context),
    ],
  );
  return switch (result) {
    AdaptiveDialogResult.primary => VehicleType.train,
    AdaptiveDialogResult.secondary => VehicleType.metro,
    AdaptiveDialogResult.neutral => VehicleType.rail,
    AdaptiveDialogResult.cancelled => null,
  };
}

/// Every vehicle type, as a picker sheet. Null when closed.
Future<VehicleType?> showVehicleTypePickerCupertino(
  BuildContext context,
) async {
  final loc = AppLocalizations.of(context)!;
  VehicleType? picked;
  await showBottomSheetPicker<VehicleType?>(
    context: context,
    title: loc.prerecorderSelectVehicleType,
    selected: null,
    options: [
      for (final type in VehicleType.values)
        if (type != VehicleType.unknown && type != VehicleType.poi)
          BottomSheetPickerOption(
            value: type,
            label: type.label(context),
            leading: SprVehicleTile(type: type),
          ),
    ],
    onChanged: (type) => picked = type,
  );
  return picked;
}

/// The stations found around the new Geolog, nearest first as the server
/// sends them, then "Unknown station", as a picker sheet. Null when closed.
Future<StationChoice?> showStationSelectionCupertino(
  BuildContext context,
  List<StationCandidate> stations,
) async {
  final loc = AppLocalizations.of(context)!;
  const unknown = -1;
  StationChoice? picked;
  await showBottomSheetPicker<int?>(
    context: context,
    title: loc.prerecorderSelectStation,
    selected: null,
    options: [
      for (var i = 0; i < stations.length; i++)
        BottomSheetPickerOption(
          value: i,
          label: stations[i].$1 ?? '',
          subtitle: loc.prerecorderAway(formatNumber(context, stations[i].$4)),
          leading: SprVehicleTile(type: stations[i].$3),
        ),
      BottomSheetPickerOption(
        value: unknown,
        label: loc.prerecorderUnknownStation,
        leading: const SprVehicleTile(type: VehicleType.unknown, unknown: true),
      ),
    ],
    onChanged: (i) {
      if (i == null) return;
      if (i == unknown) {
        picked = (null, null, VehicleType.unknown);
      } else {
        final (name, address, type, _) = stations[i];
        picked = (name, address, type);
      }
    },
  );
  return picked;
}

/// Which Geolog a conflicting note field is taken from, as an action sheet
/// ("Departure: 12 €", "Arrival: 15 €"). Null when cancelled.
Future<GeologNoteSide?> showNoteConflictCupertino(
  BuildContext context, {
  required String title,
  required String departureValue,
  required String arrivalValue,
}) async {
  final loc = AppLocalizations.of(context)!;
  final result = await AdaptiveDialog.show(
    context: context,
    title: title,
    message: loc.geologNoteConflictMessage,
    useActionSheetOnIOS: true,
    actions: [
      AdaptiveDialogAction(
        label: '${loc.addTripDeparture}${_colon(context)}$departureValue',
        result: AdaptiveDialogResult.primary,
      ),
      AdaptiveDialogAction(
        label: '${loc.addTripArrival}${_colon(context)}$arrivalValue',
        result: AdaptiveDialogResult.secondary,
      ),
      AdaptiveDialogAction(
        label: MaterialLocalizations.of(context).cancelButtonLabel,
        result: AdaptiveDialogResult.cancelled,
      ),
    ],
  );
  return switch (result) {
    AdaptiveDialogResult.primary => GeologNoteSide.departure,
    AdaptiveDialogResult.secondary => GeologNoteSide.arrival,
    _ => null,
  };
}

/// "Label: value" with the language's colon (a space before it in French,
/// a full-width one in Japanese).
String _colon(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'fr' => ' : ',
      'ja' => '：',
      _ => ': ',
    };
