import 'package:flutter/material.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_bottom_sheet.dart';

/// The trip details in a Material bottom sheet (Android).
Future<void> showTripDetailsSheetMaterial(
  BuildContext context, {
  required Trips trip,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    // The sheet manages its own scrolling and pins the action row at the bottom.
    builder: (ctx) => TripDetailsBottomSheet(trip: trip),
  );
}
