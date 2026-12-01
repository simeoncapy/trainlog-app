import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/trip_edit_copy_service.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/details_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/ticket_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/vehicle_type_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/when_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/widgets/glass_search_page.dart';
import 'package:trainlog_app/features/trips_add/operator_step_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_copy_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/cupertino/edit_trip_app_bar_cupertino.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_section_bar.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/trip_form/operator_tiles.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';

const double _barPadding = 6;

/// The edit / duplicate page, iOS (Liquid Glass): the glass ✕ with the mode
/// icon before the title, the section chips under it (they follow the
/// scroll and jump to a section), the form as inset groups reusing the add
/// wizard's iOS rows, and a floating glass bar with Save (glass, amber icon
/// and label, as the wizard's Continue). What the load has to report is a
/// glass toast.
class EditCopyCupertinoView extends StatefulWidget {
  const EditCopyCupertinoView({super.key});

  @override
  State<EditCopyCupertinoView> createState() => _EditCopyCupertinoViewState();
}

class _EditCopyCupertinoViewState extends State<EditCopyCupertinoView> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _scrollViewKey = GlobalKey();
  final Map<EditTripSection, GlobalKey> _sectionKeys = {
    for (final section in EditTripSection.trip) section: GlobalKey(),
  };

  EditTripSection _activeSection = EditTripSection.route;
  bool _isAnchorScrolling = false;

  late final EditCopyController _controller = context
      .read<EditCopyController>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_syncActiveSection);
    _controller.addListener(_reportWarning);
  }

  @override
  void dispose() {
    _controller.removeListener(_reportWarning);
    _scrollController.dispose();
    super.dispose();
  }

  /// What the load has to report, once, as a glass toast.
  void _reportWarning() {
    final controller = _controller;
    final warning = controller.warning;
    if (controller.loading || warning == null) return;
    final loc = AppLocalizations.of(context)!;
    final (message, kind) = switch (warning) {
      TripEditCopySource.upToDate => (null, AdaptiveMessageKind.info),
      TripEditCopySource.refreshedFromServer => (
        loc.editCopyTripRefreshedWarning,
        AdaptiveMessageKind.warning,
      ),
      TripEditCopySource.cacheFallback => (
        loc.editCopyServerUnreachableWarning,
        AdaptiveMessageKind.warning,
      ),
      TripEditCopySource.unavailable => (
        loc.editCopyTripUnavailableError,
        AdaptiveMessageKind.error,
      ),
    };
    // Not for an unavailable trip: the page itself says it.
    if (warning != TripEditCopySource.unavailable) {
      controller.dismissWarning();
    }
    if (message == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AdaptiveInformationMessage.showInfoWithIcon(
        context,
        message,
        kind: kind,
        duration: const Duration(seconds: 5),
      );
    });
  }

  // ─────────────────────────────────────────────────────────────
  // Anchor navigation
  // ─────────────────────────────────────────────────────────────

  Future<void> _scrollToSection(EditTripSection section) async {
    final target = _sectionKeys[section]?.currentContext;
    if (target == null) return;

    setState(() {
      _activeSection = section;
      _isAnchorScrolling = true;
    });

    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );

    if (!mounted) return;
    setState(() => _isAnchorScrolling = false);
  }

  /// The active chip is the last section whose title has passed the top of
  /// the form; the end of the form counts as reaching the last one.
  void _syncActiveSection() {
    if (_isAnchorScrolling || !_scrollController.hasClients) return;

    final viewport =
        _scrollViewKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null) return;

    EditTripSection? active;
    for (final entry in _sectionKeys.entries) {
      final box = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) continue;
      if (box.localToGlobal(Offset.zero, ancestor: viewport).dy <= 24) {
        active = entry.key;
      }
    }

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 8) {
      active = EditTripSection.trip.last;
    }

    if (active != null && active != _activeSection) {
      setState(() => _activeSection = active!);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Actions
  // ─────────────────────────────────────────────────────────────

  void _closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  Future<void> _changeVehicleType() async {
    final controller = _controller;
    final form = controller.form;
    if (form == null || !controller.canChangeVehicleType) return;
    _closeKeyboard();

    final picked = await Navigator.of(context).push<VehicleType>(
      AdaptivePageRoute.route<VehicleType>(
        (_) => _VehicleTypePickerPage(
          controller: controller,
          selected: form.vehicleType,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    controller.pickVehicleType(picked);
  }

  void _openWhenEditor() {
    final form = _controller.form;
    if (form == null) return;
    _closeKeyboard();

    Navigator.of(context).push(
      AdaptivePageRoute.route<void>(
        (_) => ChangeNotifierProvider<TripFormModel>.value(
          value: form,
          child: const _SubPage(child: WhenStepCupertino()),
        ),
      ),
    );
  }

  void _showComingSoon() {
    AdaptiveInformationMessage.showInfoWithIcon(
      context,
      AppLocalizations.of(context)!.editTripComingSoon,
    );
  }

  Future<void> _save() async {
    _closeKeyboard();
    final controller = _controller;
    final loc = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);

    switch (await controller.save()) {
      case EditCopyBusy():
        return;
      case EditCopyInvalidDate():
        if (!mounted) return;
        AdaptiveInformationMessage.showInfoWithIcon(
          context,
          loc.fillRequiredFields,
          kind: AdaptiveMessageKind.error,
        );
        await _scrollToSection(EditTripSection.when);
      case EditCopyUnchanged():
        navigator.pop();
      case EditCopySaved():
        if (!mounted) return;
        AdaptiveInformationMessage.showInfoWithIcon(
          context,
          controller.isCopy ? loc.duplicateTripSavedMsg : loc.editTripSavedMsg,
          kind: AdaptiveMessageKind.success,
        );
        navigator.pop();
      case EditCopyFailed(:final reason):
        if (!mounted) return;
        AdaptiveInformationMessage.showInfoWithIcon(
          context,
          loc.editTripSaveErrorMsg(reason),
          kind: AdaptiveMessageKind.error,
        );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────

  String? _subtitle(AppLocalizations loc, EditCopyController controller) {
    final trip = controller.trip;
    if (trip == null) return null;
    final date = trip.isUnknownPastFuture
        ? loc.addTripDateTypeUnknown
        : formatDateTime(context, trip.startDatetime, hasTime: false);
    return loc.editTripRouteSummary(
      trip.originStation,
      trip.destinationStation,
      date,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final controller = context.watch<EditCopyController>();
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final background = CupertinoDynamicColor.resolve(
      CupertinoTheme.of(context).scaffoldBackgroundColor,
      context,
    );
    final form = controller.form;
    // The bar rides above the keyboard when one is open.
    final barBottom =
        (media.viewInsets.bottom > 0
            ? media.viewInsets.bottom
            : media.padding.bottom) +
        8;
    final barHeight = GlassPrimaryButton.height + 2 * _barPadding;

    return CupertinoPageScaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: background,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CupertinoEditTripAppBar(
                title: controller.isCopy
                    ? loc.duplicateTripTitle
                    : loc.editTripTitle,
                subtitle: _subtitle(loc, controller),
                // The mode colour of the icon before the title.
                tint: controller.isCopy
                    ? theme.colorScheme.secondary
                    : theme.colorScheme.error,
                modeIcon: controller.isCopy
                    ? AdaptiveIcons.copy
                    : AdaptiveIcons.edit,
              ),
              if (controller.loading)
                const Expanded(
                  child: Center(child: CupertinoActivityIndicator()),
                )
              else if (form == null)
                Expanded(
                  child: _Unavailable(
                    message: loc.editCopyTripUnavailableError,
                  ),
                )
              else ...[
                const SizedBox(height: 4),
                EditTripSectionBar(
                  selected: _activeSection,
                  onSelected: _scrollToSection,
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: ChangeNotifierProvider<TripFormModel>.value(
                    value: form,
                    child: _Form(
                      scrollKey: _scrollViewKey,
                      scrollController: _scrollController,
                      bottomInset: barBottom + barHeight + 16,
                      sectionKeys: _sectionKeys,
                      canChangeVehicleType: controller.canChangeVehicleType,
                      onChangeVehicleType: _changeVehicleType,
                      onEditWhen: _openWhenEditor,
                      onComingSoon: _showComingSoon,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (form != null) ...[
            // The form fades out under the bar.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: barBottom + barHeight + 16,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        background.withValues(alpha: 0),
                        background.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: barBottom,
              child: LiquidGlass(
                padding: const EdgeInsets.all(_barPadding),
                child: controller.saving
                    ? const SizedBox(
                        height: GlassPrimaryButton.height,
                        child: Center(child: CupertinoActivityIndicator()),
                      )
                    : GlassPrimaryButton(
                        key: const ValueKey('edit-trip-save'),
                        label: controller.isCopy
                            ? loc.duplicateTripSaveButton
                            : loc.editTripSaveButton,
                        icon: CupertinoIcons.checkmark,
                        filled: false,
                        onPressed: _save,
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The page when there is no trip to show (server unreachable, nothing
/// cached).
class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: CupertinoColors.secondaryLabel.resolveFrom(context),
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}

/// The scrolling form, built under the form provider.
class _Form extends StatelessWidget {
  const _Form({
    required this.scrollKey,
    required this.scrollController,
    required this.bottomInset,
    required this.sectionKeys,
    required this.canChangeVehicleType,
    required this.onChangeVehicleType,
    required this.onEditWhen,
    required this.onComingSoon,
  });

  final GlobalKey scrollKey;
  final ScrollController scrollController;
  final double bottomInset;
  final Map<EditTripSection, GlobalKey> sectionKeys;
  final bool canChangeVehicleType;
  final VoidCallback onChangeVehicleType;
  final VoidCallback onEditWhen;
  final VoidCallback onComingSoon;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final form = context.watch<TripFormModel>();
    final palette = MapColorPaletteHelper.getPalette(
      context.select<SettingsProvider, MapColorPalette>(
        (s) => s.mapColorPalette,
      ),
    );
    final type = form.vehicleType ?? VehicleType.train;
    final colour = palette[type] ?? AppColors.amber;

    Widget section(EditTripSection s, List<Widget> children) => KeyedSubtree(
      key: sectionKeys[s],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [AddTripSectionTitle(s.label(loc)), ...children],
      ),
    );

    return SingleChildScrollView(
      key: scrollKey,
      controller: scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16, 4, 16, bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassFormGroup(
            children: [
              GlassFormRow(
                key: const ValueKey('edit-trip-vehicle'),
                leading: VehicleTypeBadge(type: type, colour: colour),
                title: type.label(context),
                trailing: canChangeVehicleType
                    ? GlassDisclosure(value: loc.editTripChangeVehicle)
                    : null,
                onTap: canChangeVehicleType ? onChangeVehicleType : null,
              ),
            ],
          ),
          section(EditTripSection.route, [
            GlassFormGroup(
              separatorIndent: AddTripTextRow.textIndent,
              children: [
                AddTripTextRow(
                  key: const ValueKey('edit-trip-departure'),
                  leading: RouteEndpointMarker(colour: colour, filled: false),
                  placeholder: loc.addTripDeparture,
                  initialValue: form.departureStationName,
                  onChanged: form.setDepartureDisplayName,
                ),
                AddTripTextRow(
                  key: const ValueKey('edit-trip-arrival'),
                  leading: RouteEndpointMarker(colour: colour, filled: true),
                  placeholder: loc.addTripArrival,
                  initialValue: form.arrivalStationName,
                  onChanged: form.setArrivalDisplayName,
                ),
              ],
            ),
            AddTripFootnote(loc.editTripStationNameHelper),
          ]),
          section(EditTripSection.operators, const [OperatorsGroupCupertino()]),
          section(EditTripSection.when, [
            _WhenSummary(colour: colour, onTap: onEditWhen),
          ]),
          section(EditTripSection.details, const [
            TripDetailsFieldsCupertino(),
          ]),
          // The ticket's own title would repeat the section's.
          KeyedSubtree(
            key: sectionKeys[EditTripSection.ticket],
            child: TicketFieldsCupertino(
              ticketTitle: EditTripSection.ticket.label(loc),
            ),
          ),
          section(EditTripSection.path, [
            GlassFormGroup(
              separatorIndent: 52,
              children: [
                _ComingSoonRow(
                  icon: CupertinoIcons.scribble,
                  title: loc.editTripModifyPathButton,
                  onTap: onComingSoon,
                ),
                _ComingSoonRow(
                  icon: CupertinoIcons.square_arrow_up,
                  title: loc.editTripImportGpxButton,
                  onTap: onComingSoon,
                ),
              ],
            ),
            if (form.editedRoute != null)
              AddTripFootnote(loc.editTripPathEditedNote),
          ]),
        ],
      ),
    );
  }
}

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

/// The schedule, read-only: departure and arrival (or the day, or past /
/// future) with their delays; a tap opens the wizard's "When" step.
class _WhenSummary extends StatelessWidget {
  const _WhenSummary({required this.colour, required this.onTap});

  final Color colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final model = context.watch<TripFormModel>();
    String dateTime(DateTime? d) =>
        d == null ? '—' : formatDateTime(context, d);

    final rows = switch (model.dateType) {
      DateType.precise => [
        _WhenRow(
          marker: RouteEndpointMarker(colour: colour, filled: false),
          label: loc.addTripDeparture,
          value: dateTime(model.departureDateLocal),
          delayMinutes: model.delayDepartureMinute,
          onTap: onTap,
        ),
        _WhenRow(
          marker: RouteEndpointMarker(colour: colour, filled: true),
          label: loc.addTripArrival,
          value: dateTime(model.arrivalDateLocal),
          delayMinutes: model.delayArrivalMinute,
          onTap: onTap,
        ),
      ],
      DateType.date => [
        _WhenRow(
          marker: RouteEndpointMarker(colour: colour, filled: false),
          label: loc.addTripDateTypeDate,
          value: model.departureDayDateOnly == null
              ? '—'
              : formatDateTime(
                  context,
                  model.departureDayDateOnly!,
                  hasTime: false,
                ),
          onTap: onTap,
        ),
      ],
      DateType.unknown => [
        _WhenRow(
          marker: RouteEndpointMarker(colour: colour, filled: false),
          label: loc.addTripDateTypeUnknown,
          value: model.isPast ? loc.addTripPast : loc.addTripFuture,
          onTap: onTap,
        ),
      ],
    };

    return KeyedSubtree(
      key: const ValueKey('edit-trip-when'),
      child: GlassFormGroup(separatorIndent: 52, children: rows),
    );
  }
}

class _WhenRow extends StatelessWidget {
  const _WhenRow({
    required this.marker,
    required this.label,
    required this.value,
    required this.onTap,
    this.delayMinutes,
  });

  final Widget marker;
  final String label;
  final String value;
  final int? delayMinutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 56),
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            SizedBox(width: 24, child: Center(child: marker)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: text.bodySmall?.copyWith(
                      color: secondary,
                      letterSpacing: 0,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.label.resolveFrom(context),
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
            if (delayMinutes != null) ...[
              const SizedBox(width: 8),
              DelayBadgeCupertino(minutes: delayMinutes!),
            ],
            const SizedBox(width: 8),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 15,
              color: CupertinoColors.tertiaryLabel.resolveFrom(context),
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

/// A row for an action not available yet: amber icon, title, "Soon".
class _ComingSoonRow extends StatelessWidget {
  const _ComingSoonRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassFormRow(
      leading: SizedBox(
        width: 24,
        child: Icon(
          icon,
          size: 20,
          color: CupertinoTheme.of(context).primaryColor,
        ),
      ),
      title: title,
      trailing: Text(
        AppLocalizations.of(context)!.editTripSoonBadge,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
          letterSpacing: 0,
        ),
      ),
      onTap: onTap,
    );
  }
}

/// A page pushed from the form: a glass back button above [child] (a
/// wizard step page, with its own large title).
class _SubPage extends StatelessWidget {
  const _SubPage({required this.child});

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

/// The vehicle types the trip can be given, as the wizard's grid: the
/// current type is captioned, the types it cannot change into are faded. A
/// tap picks the type and comes back to the form.
class _VehicleTypePickerPage extends StatelessWidget {
  const _VehicleTypePickerPage({
    required this.controller,
    required this.selected,
  });

  final EditCopyController controller;
  final VehicleType? selected;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final palette = MapColorPaletteHelper.getPalette(
      context.select<SettingsProvider, MapColorPalette>(
        (s) => s.mapColorPalette,
      ),
    );
    final current = controller.storedType;

    return _SubPage(
      child: AddTripStepPage(
        title: loc.editTripChangeVehicleTypeTitle,
        children: [
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              for (final type in EditCopyController.vehicleTypes)
                VehicleTypeTileCupertino(
                  key: ValueKey('edit-vehicle-tile-${type.name}'),
                  type: type,
                  colour: palette[type] ?? AppColors.amber,
                  selected: type == selected,
                  enabled: controller.canPickVehicleType(type),
                  caption: type == current
                      ? loc.editTripVehicleTypeCurrent
                      : null,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(context).pop(type);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
