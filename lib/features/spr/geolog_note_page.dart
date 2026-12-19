import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/pre_record_model.dart';
import 'package:trainlog_app/features/spr/cupertino/geolog_note_cupertino_view.dart';
import 'package:trainlog_app/features/spr/geolog_note_controller.dart';
import 'package:trainlog_app/features/spr/material/geolog_note_material_view.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/discard_changes_scope.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';

export 'package:trainlog_app/features/spr/geolog_note_controller.dart'
    show GeologNoteResult;

/// Note page of a Geolog, laid out like the trip edit/duplicate page: a
/// single station (searched among the stations around the Geolog), its
/// date, time and delay, and the trip details, ticket and operators. There
/// is no path, and the vehicle type only follows the station.
///
/// The state is in [GeologNoteController]; the page picks the Material or
/// the iOS view around it. Closing it with unsaved changes asks first. It
/// pops with a [GeologNoteResult] when saved or deleted, and with null when
/// closed.
class GeologNotePage extends StatelessWidget {
  const GeologNotePage({super.key, required this.record});

  final PreRecordModel record;

  /// App bar tint of the page, set apart from the edit (red) and duplicate
  /// (blue) pages.
  static Color appBarColour(BuildContext context) =>
      AppColors.amber.withValues(alpha: 0.25);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GeologNoteController>(
      create: (_) => GeologNoteController(record: record),
      child: Builder(
        builder: (context) => DiscardChangesScope(
          needsConfirmation: () =>
              context.read<GeologNoteController>().needsExitConfirmation,
          child: PlatformView(
            material: (_) => const GeologNoteMaterialView(),
            cupertino: (_) => const GeologNoteCupertinoView(),
          ),
        ),
      ),
    );
  }
}
