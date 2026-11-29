import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/pre_record_service.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/material/add_trip_wizard_material_view.dart';
import 'package:trainlog_app/ui/design.dart';

/// The multi-step "Add Trip" wizard. Needs a [TripFormModel] above it; owns
/// the routing web view controller of its last step and the
/// [AddTripWizardController] both views read.
class AddTripWizardPage extends StatefulWidget {
  /// Geologs to delete once the trip is saved, when the wizard was opened
  /// from the Smart Prerecorder; the vehicle type step is then skipped.
  final List<int>? preRecorderIdsToDelete;
  const AddTripWizardPage({super.key, this.preRecorderIdsToDelete});

  @override
  State<AddTripWizardPage> createState() => _AddTripWizardPageState();
}

class _AddTripWizardPageState extends State<AddTripWizardPage> {
  final _routingController = TrainlogWebPageController();

  @override
  void dispose() {
    _routingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final trips = context.read<TripsProvider>();
        return AddTripWizardController(
          model: context.read<TripFormModel>(),
          routingController: _routingController,
          insertTrip: trips.insertTrip,
          deletePreRecords: const PreRecordService().deleteByIds,
          preRecorderIdsToDelete: widget.preRecorderIdsToDelete,
        );
      },
      child: PlatformView(
        material: (_) => const AddTripWizardMaterialView(),
        // The iOS view is being written; until then iOS shows the
        // Material wizard, as before.
        cupertino: (_) => const AddTripWizardMaterialView(),
      ),
    );
  }
}
