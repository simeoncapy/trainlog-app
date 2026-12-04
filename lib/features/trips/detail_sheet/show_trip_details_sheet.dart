import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/features/trips/detail_sheet/material/show_trip_details_sheet_material.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_bottom_sheet.dart';

/// Opens the details of [trip] in a sheet: a Material bottom sheet on
/// Android, a Liquid Glass detent sheet on iOS. Call this everywhere.
Future<void> showAdaptiveTripBottomSheet(
  BuildContext context, {
  required Trips trip,
}) => byDesign(
  context,
  material: () => showTripDetailsSheetMaterial(context, trip: trip),
  cupertino: () => _showTripCardCupertino(context, trip: trip),
);

/// Apple: an iOS 26 Liquid Glass sheet. It opens at a glass medium detent
/// over the map and can be pulled up to an opaque large detent; swiping down
/// past the medium detent dismisses it. The details keep their action row
/// pinned below the scrolling content.
Future<void> _showTripCardCupertino(
  BuildContext context, {
  required Trips trip,
}) {
  return showAppleDetentSheet<void>(
    context: context,
    halfSize: 0.55,
    // The header's ✕ sits level with the filter sheets' one.
    topInset: kAppleSheetHeaderInset,
    builder: (ctx) => TripDetailsBottomSheet(trip: trip),
  );
}
