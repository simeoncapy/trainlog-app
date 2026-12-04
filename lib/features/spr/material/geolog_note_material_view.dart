import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/spr/geolog_note_controller.dart';
import 'package:trainlog_app/features/spr/geolog_note_page.dart';
import 'package:trainlog_app/features/spr/geolog_station_search_page.dart';
import 'package:trainlog_app/features/spr/widgets/geolog_note_station_section.dart';
import 'package:trainlog_app/features/spr/widgets/geolog_note_when_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_details_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_operator_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/sections/edit_trip_ticket_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_app_bar.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_section_bar.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_vehicle_card.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/section_anchors.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/primary_action_button.dart';

/// The Geolog note page, Material: laid out like the trip edit page, with a
/// bar tinted amber, the sticky section bar, the form cards and the save
/// button at the bottom.
class GeologNoteMaterialView extends StatefulWidget {
  const GeologNoteMaterialView({super.key});

  @override
  State<GeologNoteMaterialView> createState() => _GeologNoteMaterialViewState();
}

class _GeologNoteMaterialViewState extends State<GeologNoteMaterialView>
    with SectionAnchors {
  @override
  List<EditTripSection> get anchorSections => EditTripSection.geologNote;

  late final GeologNoteController _controller = context
      .read<GeologNoteController>();

  Future<void> _searchStation() async {
    final record = _controller.record;
    final lat = record.lat;
    final long = record.long;
    if (lat == null || long == null) return;

    final picked = await Navigator.of(context).push<StationChoice>(
      AdaptivePageRoute.route<StationChoice>(
        (_) => GeologStationSearchPage(lat: lat, long: long),
      ),
    );
    if (picked == null || !mounted) return;
    _controller.pickStation(picked);
  }

  void _save() => Navigator.of(context).pop(_controller.save());

  Future<void> _delete() async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await AdaptiveDialog.confirmDelete(
      context: context,
      title: loc.geologNoteDeleteButton,
      message: loc.geologNoteDeleteConfirm,
      confirmLabel: MaterialLocalizations.of(context).deleteButtonTooltip,
      // This page sits on the root navigator, which can therefore always
      // pop: without this the confirmation would silently be skipped.
      skipWhenRootCanPop: false,
    );
    if (!confirmed || !mounted) return;
    Navigator.of(context).pop(_controller.delete());
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final controller = context.watch<GeologNoteController>();
    final record = controller.record;
    final (stationName, _, _) = controller.station;

    return Scaffold(
      appBar: EditTripAppBar(
        title: loc.geologNoteTitle,
        subtitle: loc.geologNoteSummary(
          stationName ?? loc.prerecorderUnknownStation,
          formatDateTime(context, record.dateTime, hasTime: false),
        ),
        tint: GeologNotePage.appBarColour(context),
        appleModeIcon: AdaptiveIcons.note,
        actionIcon: !record.hasNote ? null : AdaptiveIcons.deleteOutline,
        actionTooltip: loc.geologNoteDeleteButton,
        onAction: _delete,
        actionDestructive: true,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            EditTripSectionBar(
              selected: activeSection,
              onSelected: scrollToSection,
              sections: EditTripSection.geologNote,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ChangeNotifierProvider<TripFormModel>.value(
                value: controller.form,
                child: Builder(builder: _formScrollView),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: PrimaryActionButton(
                label: loc.geologNoteSaveButton,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formScrollView(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<GeologNoteController>();
    final settings = context.watch<SettingsProvider>();
    final colours = MapColorPaletteHelper.getPalette(settings.mapColorPalette);
    final (stationName, _, type) = controller.station;
    final vehicleColour = colours[type] ?? theme.colorScheme.primary;

    return SingleChildScrollView(
      key: anchorScrollKey,
      controller: anchorScroll,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The vehicle type follows the station: it is not changed here.
          EditTripVehicleCard(
            type: type,
            colour: vehicleColour,
            onChange: () {},
            canChange: false,
          ),
          const SizedBox(height: 24),
          _section(
            EditTripSection.station,
            GeologNoteStationSection(
              stationName: stationName,
              type: type,
              colour: vehicleColour,
              lat: controller.record.lat,
              long: controller.record.long,
              onSearch: _searchStation,
            ),
          ),
          const SizedBox(height: 24),
          _section(EditTripSection.operators, const EditTripOperatorSection()),
          const SizedBox(height: 24),
          _section(
            EditTripSection.when,
            GeologNoteWhenSection(
              recordedDateTime: controller.record.dateTime,
              dateTime: controller.dateTime,
              delayMinutes: controller.delayMinutes,
              onDateTimeChanged: controller.setDateTime,
              onDelayChanged: controller.setDelayMinutes,
            ),
          ),
          const SizedBox(height: 24),
          _section(EditTripSection.details, const EditTripDetailsSection()),
          const SizedBox(height: 24),
          _section(
            EditTripSection.ticket,
            const EditTripTicketSection(showVisibility: false),
          ),
        ],
      ),
    );
  }

  Widget _section(EditTripSection section, Widget child) => anchorSection(
    section,
    EditTripSectionBlock(section: section, child: child),
  );
}
