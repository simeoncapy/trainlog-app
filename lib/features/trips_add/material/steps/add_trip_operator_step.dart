import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/trips_add/operator_step_controller.dart';
import 'package:trainlog_app/widgets/trip_form/operator_search_overlay.dart';
import 'package:trainlog_app/widgets/trip_form/operator_tiles.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';

/// Step 3 of the "Add Trip" wizard: operator selection.
///
/// Shows a search field opening the app's full-screen search overlay, the
/// "Selected operators" block (with a trailing cross to remove each entry)
/// and, below it, route-relevant suggestions from the local trips database
/// ([OperatorStepController]). Selecting a suggestion moves it up into
/// the selected block. Custom operators are created from inside the overlay
/// via a dashed button that appears once the user has typed something; they
/// get the app's monogram as placeholder logo.
class AddTripOperatorStep extends StatefulWidget {
  const AddTripOperatorStep({super.key});

  @override
  State<AddTripOperatorStep> createState() => _AddTripOperatorStepState();
}

class _AddTripOperatorStepState extends State<AddTripOperatorStep> {
  late final OperatorStepController _operators;

  late final OperatorSearchOverlay _searchOverlay = OperatorSearchOverlay(
    onSelected: _operators.add,
    onClosed: () {
      if (mounted) setState(() {});
    },
  );

  @override
  void initState() {
    super.initState();
    final trainlog = context.read<TrainlogProvider>();
    final trips = context.read<TripsProvider>();
    trainlog.reloadOperatorList();
    _operators = OperatorStepController(
      model: context.read<TripFormModel>(),
      repository: () => trips.repository,
      closestOperators: (q, limit) =>
          trainlog.getClosestOperators(q, limit: limit),
    )..addListener(_onSuggestions);
  }

  void _onSuggestions() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searchOverlay.dispose();
    _operators
      ..removeListener(_onSuggestions)
      ..dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    context.watch<TripFormModel>();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    final selected = _operators.selected;
    final suggestions = _operators.suggestions;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.addTripOperatorTitle,
            style: AppTheme.displayFont.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),

          // Search field: opens the full-screen search overlay.
          TextFormField(
            readOnly: true,
            onTap: () => _searchOverlay.open(context),
            decoration: InputDecoration(
              hintText: loc.addTripOperatorHint,
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),

          // Selected operators — directly above the suggestions.
          if (selected.isNotEmpty) ...[
            TripFormSectionLabel(loc.addTripSelectedOperators),
            const SizedBox(height: 8),
            TripFormCard(
              children: [
                for (final op in selected)
                  OperatorRow(
                    name: op,
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      tooltip:
                          MaterialLocalizations.of(context).deleteButtonTooltip,
                      onPressed: () => _operators.remove(op),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
          ],

          // Suggestions from the local trips database.
          if (suggestions.isNotEmpty) ...[
            TripFormSectionLabel(loc.addTripSuggestedOperators),
            const SizedBox(height: 8),
            TripFormCard(
              children: [
                for (final suggestion in suggestions)
                  OperatorRow(
                    name: suggestion.name,
                    subtitle:
                        loc.addTripOperatorTripCount(suggestion.tripCount),
                    trailing: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(
                        Icons.radio_button_unchecked,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                    onTap: () => _operators.add(suggestion.name),
                  ),
              ],
            ),
            const SizedBox(height: 8,),
            Text(
              loc.addTripSuggestedOperatorsHelper,
              softWrap: true,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
