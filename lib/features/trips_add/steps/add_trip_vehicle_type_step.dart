import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/widgets/trip_form/vehicle_type_grid.dart';

/// Step 1 of the "Add Trip" wizard: vehicle type selection.
///
/// Shows a bold headline, a muted instruction subtitle and the shared
/// [VehicleTypeGrid] of large selectable cards, one per vehicle category.
class AddTripVehicleTypeStep extends StatelessWidget {
  const AddTripVehicleTypeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TripFormModel>();

    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.addTripVehicleTypeTitle,
            style: AppTheme.displayFont.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            loc.addTripVehicleTypeSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          VehicleTypeGrid(
            selected: model.vehicleType,
            columns: 3,
            onSelected: context.read<AddTripWizardController>().pickVehicleType,
          ),
        ],
      ),
    );
  }
}
