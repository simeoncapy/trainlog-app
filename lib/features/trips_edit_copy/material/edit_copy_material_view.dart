import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/services/api/trips_api.dart';
import 'package:trainlog_app/core/services/trip_edit_copy_service.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_copy_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_page.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_vehicle_type_page.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_when_page.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_details_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_operator_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_path_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_route_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_ticket_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_when_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_app_bar.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_section_bar.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_vehicle_card.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/error_banner.dart';
import 'package:trainlog_app/widgets/primary_action_button.dart';

/// The edit / duplicate page, Material: a bar tinted by the mode, anything
/// the load has to report as an [ErrorBanner] above the sticky section bar,
/// the form blocks in one scroll view, and the save button at the bottom.
class EditCopyMaterialView extends StatefulWidget {
  const EditCopyMaterialView({super.key});

  @override
  State<EditCopyMaterialView> createState() => _EditCopyMaterialViewState();
}

class _EditCopyMaterialViewState extends State<EditCopyMaterialView> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _scrollViewKey = GlobalKey();
  final Map<EditTripSection, GlobalKey> _sectionKeys = {
    for (final section in EditTripSection.trip) section: GlobalKey(),
  };

  EditTripSection _activeSection = EditTripSection.route;

  /// True while an anchor tap animates the scroll view, so the pill the user
  /// asked for is not overridden by the positions scrolled past on the way.
  bool _isAnchorScrolling = false;

  EditCopyController get _controller => context.read<EditCopyController>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_syncActiveSection);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────
  // Anchor navigation
  // ─────────────────────────────────────────────────────────────

  /// Drives the form to [section], the way an anchor link would.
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

  /// Keeps the selected pill in sync with what the user scrolled to: the
  /// active section is the last one whose header has passed the top of the
  /// viewport.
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

    // The last section rarely reaches the top of the viewport; hitting the
    // end of the list counts as reaching it.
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

  /// Opens the vehicle type page and keeps the pick in the form. The change
  /// itself is only sent when the whole edit is saved (see [_save]).
  Future<void> _changeVehicleType() async {
    final controller = _controller;
    final form = controller.form;
    if (form == null || !controller.canChangeVehicleType) return;

    final picked = await Navigator.of(context).push<VehicleType>(
      AdaptivePageRoute.route<VehicleType>(
        (_) => EditTripVehicleTypePage(
          currentType:
              controller.storedType ?? form.vehicleType ?? VehicleType.train,
          selectedType: form.vehicleType,
        ),
      ),
    );

    if (picked == null || !mounted) return;
    controller.pickVehicleType(picked);
  }

  void _openWhenEditor() {
    final form = _controller.form;
    if (form == null) return;

    Navigator.of(context).push(
      AdaptivePageRoute.route<void>(
        (_) => ChangeNotifierProvider<TripFormModel>.value(
          value: form,
          child: const EditTripWhenPage(),
        ),
      ),
    );
  }

  /// Opens the path editor. The path drawn there is kept in the form and only
  /// sent when the whole edit is saved (see [_save]).
  // Unused while path editing waits on the backend (see the TODO in build).
  // ignore: unused_element
  void _openPathEditor() {
    final form = _controller.form;
    if (form == null) return;

    // A point of interest is a single marker: there is no path to draw.
    if (form.vehicleType == VehicleType.poi) {
      _showComingSoon();
      return;
    }

    Navigator.of(context).push(
      AdaptivePageRoute.route<bool>(
        (_) => ChangeNotifierProvider<TripFormModel>.value(
          value: form,
          child: const EditTripPathPage(),
        ),
      ),
    );
  }

  /// Writes the form back to the server and closes the page: the edited trip,
  /// or a new trip for a duplicate.
  Future<void> _save() async {
    final controller = _controller;
    final loc = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);

    switch (await controller.save()) {
      case EditCopyBusy():
        return;
      case EditCopyInvalidDate():
        AdaptiveInformationMessage.showInfo(
          loc.fillRequiredFields,
          replace: true,
        );
        await _scrollToSection(EditTripSection.when);
      case EditCopyUnchanged():
        navigator.pop();
      case EditCopySaved():
        if (!mounted) return;
        AdaptiveInformationMessage.showInfo(
          controller.isCopy ? loc.duplicateTripSavedMsg : loc.editTripSavedMsg,
          replace: true,
        );
        navigator.pop();
      case EditCopyFailed(:final reason):
        if (!mounted) return;
        AdaptiveInformationMessage.showInfo(
          loc.editTripSaveErrorMsg(reason),
          replace: true,
        );
    }
  }

  /// Placeholder for the actions whose logic is not implemented yet.
  void _showComingSoon() {
    final loc = AppLocalizations.of(context)!;
    AdaptiveInformationMessage.showInfo(loc.editTripComingSoon, replace: true);
  }

  // ─────────────────────────────────────────────────────────────
  // Header
  // ─────────────────────────────────────────────────────────────

  String _title(AppLocalizations loc, EditCopyController controller) =>
      controller.isCopy ? loc.duplicateTripTitle : loc.editTripTitle;

  /// "Frankfurt → Offenburg • 30 Mar 2026" — the trip as it was loaded, so it
  /// keeps identifying the trip whatever the form already changed.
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

  /// The banner to show for the current load outcome, or null when the data
  /// came back exactly as cached.
  ({String message, ErrorSeverity severity})? _warning(
    AppLocalizations loc,
    EditCopyController controller,
  ) {
    switch (controller.warning) {
      case null:
      case TripEditCopySource.upToDate:
        return null;
      case TripEditCopySource.refreshedFromServer:
        return (
          message: loc.editCopyTripRefreshedWarning,
          severity: ErrorSeverity.warning,
        );
      case TripEditCopySource.cacheFallback:
        return (
          message: loc.editCopyServerUnreachableWarning,
          severity: ErrorSeverity.warning,
        );
      case TripEditCopySource.unavailable:
        return (
          message: loc.editCopyTripUnavailableError,
          severity: ErrorSeverity.error,
        );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final controller = context.watch<EditCopyController>();
    final warning = _warning(loc, controller);

    return Scaffold(
      appBar: EditTripAppBar(
        title: _title(loc, controller),
        subtitle: _subtitle(loc, controller),
        tint: controller.mode == EditCopy.edit
            ? Theme.of(context).colorScheme.error.withValues(alpha: 0.2)
            : Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
        appleModeIcon: controller.mode == EditCopy.edit
            ? AdaptiveIcons.edit
            : AdaptiveIcons.copy,
      ),
      body: SafeArea(top: false, child: _body(loc, controller, warning)),
    );
  }

  Widget _body(
    AppLocalizations loc,
    EditCopyController controller,
    ({String message, ErrorSeverity severity})? warning,
  ) {
    if (controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final form = controller.form;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Anything the loader has to report sits above the section bar.
        if (warning != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: ErrorBanner(
              message: warning.message,
              severity: warning.severity,
              onClose: controller.dismissWarning,
            ),
          ),
        if (form == null)
          const Expanded(child: SizedBox.shrink())
        else ...[
          const SizedBox(height: 12),
          EditTripSectionBar(
            selected: _activeSection,
            onSelected: _scrollToSection,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ChangeNotifierProvider<TripFormModel>.value(
              value: form,
              child: Builder(builder: _formScrollView),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: controller.saving
                ? const SizedBox(
                    height: 52,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : PrimaryActionButton(
                    label: controller.mode == EditCopy.edit
                        ? loc.editTripSaveButton
                        : loc.duplicateTripSaveButton,
                    onPressed: _save,
                  ),
          ),
        ],
      ],
    );
  }

  /// The scrolling form. Built under the form provider, so [context] here is
  /// the one carrying it.
  Widget _formScrollView(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();
    final colours = MapColorPaletteHelper.getPalette(settings.mapColorPalette);
    final form = context.watch<TripFormModel>();
    final vehicleType = form.vehicleType ?? VehicleType.train;
    final vehicleColour = colours[vehicleType] ?? theme.colorScheme.primary;

    return SingleChildScrollView(
      key: _scrollViewKey,
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditTripVehicleCard(
            type: vehicleType,
            colour: vehicleColour,
            onChange: _changeVehicleType,
            canChange: _controller.canChangeVehicleType,
          ),
          const SizedBox(height: 24),
          _section(
            EditTripSection.route,
            EditTripRouteSection(markerColour: vehicleColour),
          ),
          const SizedBox(height: 24),
          _section(EditTripSection.operators, const EditTripOperatorSection()),
          const SizedBox(height: 24),
          _section(
            EditTripSection.when,
            EditTripWhenSection(
              markerColour: vehicleColour,
              onEdit: _openWhenEditor,
            ),
          ),
          const SizedBox(height: 24),
          _section(EditTripSection.details, const EditTripDetailsSection()),
          const SizedBox(height: 24),
          _section(EditTripSection.ticket, const EditTripTicketSection()),
          const SizedBox(height: 24),
          _section(
            EditTripSection.path,
            // TODO: open the GPX import once it exists.
            EditTripPathSection(
              // TODO(backend): restore `_openPathEditor` once the backend PR
              // for editing a trip's path is approved.
              onModifyPath: _showComingSoon,
              onImportGpx: _showComingSoon,
              pathEdited: form.editedRoute != null,
            ),
          ),
        ],
      ),
    );
  }

  /// A form block, keyed so the section bar can scroll to its header.
  Widget _section(EditTripSection section, Widget child) {
    return KeyedSubtree(
      key: _sectionKeys[section],
      child: EditTripSectionBlock(section: section, child: child),
    );
  }
}
