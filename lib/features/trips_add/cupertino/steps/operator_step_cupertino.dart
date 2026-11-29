import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/widgets/glass_search_page.dart';
import 'package:trainlog_app/features/trips_add/operator_step_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/trip_form/operator_tiles.dart';

/// Operator step, iOS: a glass search field opening the glass search page
/// (with "add as a custom operator" once something is typed), the picked
/// operators (swipe left or ✕ to remove), then the suggestions from the
/// user's own trips, each added with its + button.
class OperatorStepCupertino extends StatefulWidget {
  const OperatorStepCupertino({super.key});

  @override
  State<OperatorStepCupertino> createState() => _OperatorStepCupertinoState();
}

class _OperatorStepCupertinoState extends State<OperatorStepCupertino> {
  late final OperatorStepController _operators;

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
    );
  }

  @override
  void dispose() {
    _operators.dispose();
    super.dispose();
  }

  Future<void> _openSearch() async {
    final loc = AppLocalizations.of(context)!;
    final picked = await showGlassSearchPage<String>(
      context,
      placeholder: loc.addTripOperatorHint,
      search: (q) => _operators.search(q),
      title: (op) => op,
      leading: (op) => OperatorLogo(name: op),
      extraRow: GlassSearchExtraRow(
        label: (_) => loc.addTripAddCustomOperator,
        icon: CupertinoIcons.plus_circle_fill,
        value: (q) => q.trim().isEmpty ? null : q.trim(),
      ),
    );
    if (picked != null) _operators.addTyped(picked);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return ListenableBuilder(
      listenable: Listenable.merge([_operators, _operators.model]),
      builder: (context, _) {
        final selected = _operators.selected;
        final suggestions = _operators.suggestions;
        return AddTripStepPage(
          title: loc.addTripOperatorTitle,
          children: [
            GestureDetector(
              key: const ValueKey('operator-search'),
              behavior: HitTestBehavior.opaque,
              onTap: _openSearch,
              child: LiquidGlass(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(CupertinoIcons.search, size: 18, color: secondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        loc.addTripOperatorHint,
                        style: text.bodyLarge?.copyWith(
                          color: secondary,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (selected.isNotEmpty) ...[
              AddTripSectionTitle(loc.addTripSelectedOperators),
              SwipeActionsScope(
                child: AppGroupedSection(
                  dividerIndent: 64,
                  children: [
                    for (final op in selected)
                      AppListTile(
                        key: ValueKey('operator-selected-$op'),
                        leading: OperatorLogo(name: op),
                        title: Text(op),
                        trailing: CupertinoButton(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(32, 32),
                          onPressed: () => _operators.remove(op),
                          child: Icon(
                            CupertinoIcons.xmark_circle_fill,
                            size: 22,
                            color: CupertinoColors.tertiaryLabel.resolveFrom(
                              context,
                            ),
                            semanticLabel: MaterialLocalizations.of(
                              context,
                            ).deleteButtonTooltip,
                          ),
                        ),
                        swipeActions: [
                          SwipeAction(
                            icon: AdaptiveIcons.delete,
                            label: MaterialLocalizations.of(
                              context,
                            ).deleteButtonTooltip,
                            isDestructive: true,
                            onPressed: () => _operators.remove(op),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
            if (suggestions.isNotEmpty) ...[
              AddTripSectionTitle(loc.addTripSuggestedOperators),
              AppGroupedSection(
                dividerIndent: 64,
                children: [
                  for (final s in suggestions)
                    AppListTile(
                      key: ValueKey('operator-suggestion-${s.name}'),
                      leading: OperatorLogo(name: s.name),
                      title: Text(s.name),
                      subtitle: Text(loc.addTripOperatorTripCount(s.tripCount)),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _operators.add(s.name);
                      },
                      trailing: Icon(
                        CupertinoIcons.plus_circle,
                        size: 24,
                        color: CupertinoTheme.of(context).primaryColor,
                      ),
                    ),
                ],
              ),
              AddTripFootnote(loc.addTripSuggestedOperatorsHelper),
            ],
          ],
        );
      },
    );
  }
}
