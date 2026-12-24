import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/trips_api.dart';
import 'package:trainlog_app/core/services/trip_edit_copy_service.dart';
import 'package:trainlog_app/features/trips_edit_copy/cupertino/edit_copy_cupertino_view.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_copy_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/material/edit_copy_material_view.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/discard_changes_scope.dart';
import 'package:trainlog_app/ui/design.dart';

/// Page backing both "Edit" and "Duplicate" on a trip.
///
/// The state and the actions (loading through [TripEditCopyService], the
/// vehicle type rules, saving or duplicating) are in [EditCopyController];
/// the page picks the Material or the iOS view around it. Closing the page
/// with unsaved changes asks first, on both designs.
class EditCopyPage extends StatelessWidget {
  /// Id of the trip to edit, or of the trip to copy from.
  final int tripId;

  /// Whether the page edits [tripId] in place or seeds a new trip from it.
  final EditCopy mode;

  const EditCopyPage({super.key, required this.tripId, required this.mode});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<EditCopyController>(
      create: (context) {
        final trainlog = context.read<TrainlogProvider>();
        final tickets = context.read<TicketsProvider?>();
        final tags = context.read<TagsProvider?>();
        return EditCopyController(
          tripId: tripId,
          mode: mode,
          username: trainlog.username,
          service: TripEditCopyService(
            api: trainlog.tripsApi,
            trips: context.read<TripsProvider>(),
          ),
          ticketIdsOf: (id) => tickets != null && tickets.hasData
              ? [for (final t in tickets.list.ofTrip(id)) t.uid]
              : null,
          tagIdsOf: (id) => tags != null && tags.hasData
              ? [for (final t in tags.list.ofTrip(id)) t.uid]
              : null,
        )..load();
      },
      child: Builder(
        builder: (context) => DiscardChangesScope(
          needsConfirmation: () =>
              context.read<EditCopyController>().needsExitConfirmation,
          child: PlatformView(
            material: (_) => const EditCopyMaterialView(),
            cupertino: (_) => const EditCopyCupertinoView(),
          ),
        ),
      ),
    );
  }
}
