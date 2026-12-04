import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/widgets/glass_search_page.dart';
import 'package:trainlog_app/features/trips_add/operator_step_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/trip_form/operator_tiles.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

// iOS rows shared by the trip form pages (edit / duplicate, Geolog note).

/// A vehicle type's icon on a rounded square in its map colour, as on the
/// wizard's tiles.
class VehicleTypeBadge extends StatelessWidget {
  const VehicleTypeBadge({super.key, required this.type, required this.colour});

  final VehicleType type;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colour,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      child: SizedBox.square(
        dimension: 30,
        child: IconTheme(
          data: const IconThemeData(color: CupertinoColors.white, size: 18),
          child: Center(child: type.icon()),
        ),
      ),
    );
  }
}

/// The trip's operators as rows of an inset group (✕ or swipe left to
/// remove), then "Add operator" opening the wizard's glass search, with
/// "add as a custom operator" once something is typed.
class OperatorsGroupCupertino extends StatefulWidget {
  const OperatorsGroupCupertino({super.key});

  @override
  State<OperatorsGroupCupertino> createState() =>
      _OperatorsGroupCupertinoState();
}

class _OperatorsGroupCupertinoState extends State<OperatorsGroupCupertino> {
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
    FocusManager.instance.primaryFocus?.unfocus();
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
    final delete = MaterialLocalizations.of(context).deleteButtonTooltip;
    final amber = CupertinoTheme.of(context).primaryColor;

    return ListenableBuilder(
      listenable: Listenable.merge([_operators, _operators.model]),
      builder: (context, _) => SwipeActionsScope(
        child: AppGroupedSection(
          dividerIndent: 64,
          children: [
            for (final op in _operators.selected)
              AppListTile(
                key: ValueKey('edit-trip-operator-$op'),
                leading: OperatorLogo(name: op),
                title: Text(op),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(32, 32),
                  onPressed: () => _operators.remove(op),
                  child: Icon(
                    CupertinoIcons.xmark_circle_fill,
                    size: 22,
                    color: CupertinoColors.tertiaryLabel.resolveFrom(context),
                    semanticLabel: delete,
                  ),
                ),
                swipeActions: [
                  SwipeAction(
                    icon: AdaptiveIcons.delete,
                    label: delete,
                    isDestructive: true,
                    onPressed: () => _operators.remove(op),
                  ),
                ],
              ),
            AppListTile(
              key: const ValueKey('edit-trip-add-operator'),
              leading: Icon(
                CupertinoIcons.plus_circle_fill,
                size: 26,
                color: amber,
              ),
              title: Text(
                loc.editTripAddOperatorButton,
                style: TextStyle(color: amber),
              ),
              onTap: _openSearch,
            ),
          ],
        ),
      ),
    );
  }
}

/// A delay in minutes: red when late, green when early, grey on time.
class DelayBadgeCupertino extends StatelessWidget {
  const DelayBadgeCupertino({super.key, required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final colour = minutes == 0
        ? CupertinoColors.secondaryLabel.resolveFrom(context)
        : minutes > 0
        ? CupertinoColors.systemRed.resolveFrom(context)
        : CupertinoColors.systemGreen.resolveFrom(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colour.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Text(
          '${minutes >= 0 ? '+' : '-'}${minutes.abs()} min',
          style: AppTheme.monoFont.copyWith(
            fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
            fontWeight: FontWeight.w700,
            color: colour,
          ),
        ),
      ),
    );
  }
}

/// A page pushed from the form: a glass back button above [child] (a
/// wizard step page, with its own large title).
class TripFormSubPageCupertino extends StatelessWidget {
  const TripFormSubPageCupertino({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return CupertinoPageScaffold(
      backgroundColor: CupertinoDynamicColor.resolve(
        CupertinoTheme.of(context).scaffoldBackgroundColor,
        context,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: media.padding.top),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: GlassIconButton(
                icon: CupertinoIcons.chevron_back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          Expanded(
            child: AddTripBarInset(height: media.padding.bottom, child: child),
          ),
        ],
      ),
    );
  }
}
