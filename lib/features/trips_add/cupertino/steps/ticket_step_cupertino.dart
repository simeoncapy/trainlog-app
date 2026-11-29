import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/energy_type.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/settings/settings_controller.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/adaptive/bottom_sheet_picker.dart';
import 'package:trainlog_app/ui/cupertino/glass_date_popover.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/number_formatter.dart';

/// Ticket and extras, iOS: price (with the currency as a compact button)
/// and purchase date in one inset group, then energy and visibility as
/// text-only segmented controls.
class TicketStepCupertino extends StatefulWidget {
  const TicketStepCupertino({super.key});

  @override
  State<TicketStepCupertino> createState() => _TicketStepCupertinoState();
}

class _TicketStepCupertinoState extends State<TicketStepCupertino> {
  late final TextEditingController _price;

  @override
  void initState() {
    super.initState();
    final model = context.read<TripFormModel>();
    final trainlog = context.read<TrainlogProvider>();
    _price = TextEditingController(text: model.price?.toString() ?? '');
    context.read<AddTripWizardController>().prepareTicketDefaults(
      defaultCurrency: context.read<SettingsProvider>().currency,
      fetchAccountSettings: trainlog.fetchAccountSettings,
      visibilitySettingKey: SettingsController.accountSettingsKeyVisibility,
    );
    if (trainlog.availableCurrencies.isEmpty) {
      trainlog.reloadAvailableCurrencies();
    }
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickCurrency(TripFormModel model) async {
    final loc = AppLocalizations.of(context)!;
    final codes = context.read<TrainlogProvider>().availableCurrencies;
    final current = model.currencyCode ?? '';
    final options = {...codes, if (current.isNotEmpty) current}.toList()
      ..sort();
    await showBottomSheetPicker<String>(
      context: context,
      title: loc.addTripCurrency,
      options: [
        for (final c in options) BottomSheetPickerOption(value: c, label: c),
      ],
      selected: current,
      onChanged: (c) => setState(() => model.currencyCode = c),
    );
  }

  Future<void> _pickPurchaseDate(TripFormModel model) async {
    final picked = await showGlassDatePopover(
      context,
      initial: model.purchaseDate ?? DateTime.now(),
      minimum: DateTime(1900),
    );
    if (picked != null) setState(() => model.purchaseDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final model = context.watch<TripFormModel>();
    final theme = Theme.of(context);
    final purchase = model.purchaseDate;

    return AddTripStepPage(
      title: loc.addTripTicketExtrasTitle,
      children: [
        AddTripSectionTitle(
          '${loc.addTripTicketTitle} (${loc.addTripOptional})',
        ),
        GlassFormGroup(
          children: [
            GlassFormRow(
              title: loc.addTripPrice,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 110,
                    child: CupertinoTextField.borderless(
                      key: const ValueKey('ticket-price'),
                      controller: _price,
                      placeholder: '0',
                      textAlign: TextAlign.end,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [DecimalTextInputFormatter()],
                      style: AppTheme.monoFont.copyWith(
                        fontSize: theme.textTheme.bodyLarge?.fontSize,
                        fontWeight: FontWeight.w700,
                        color: CupertinoColors.label.resolveFrom(context),
                      ),
                      onChanged: (v) =>
                          model.price = double.tryParse(v.replaceAll(',', '.')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassDateButton(
                    text: model.currencyCode ?? '—',
                    isSet: true,
                    onTap: () => _pickCurrency(model),
                  ),
                ],
              ),
            ),
            GlassFormRow(
              title: loc.addTripPurchaseDate,
              trailing: GlassDateButton(
                text: purchase == null
                    ? loc.addTripDurationNotSet
                    : formatDateTime(context, purchase, hasTime: false),
                isSet: purchase != null,
                onTap: () => _pickPurchaseDate(model),
                onClear: purchase == null
                    ? null
                    : () => setState(() => model.purchaseDate = null),
              ),
            ),
          ],
        ),
        AddTripSectionTitle(loc.energy),
        AdaptiveSegmentedButton.build<EnergyType>(
          context: context,
          segments: [
            AdaptiveSegmentedButtonSegment(
              value: EnergyType.auto,
              label: Text(loc.auto),
            ),
            AdaptiveSegmentedButtonSegment(
              value: EnergyType.electric,
              label: Text(loc.energyElectric),
            ),
            AdaptiveSegmentedButtonSegment(
              value: EnergyType.thermic,
              label: Text(loc.energyThermic),
            ),
          ],
          selectedValue: model.energyType,
          onChanged: model.setEnergyType,
        ),
        AddTripSectionTitle(loc.visibility),
        AdaptiveSegmentedButton.build<TripVisibility>(
          context: context,
          segments: [
            AdaptiveSegmentedButtonSegment(
              value: TripVisibility.public,
              label: Text(loc.visibilityPublic),
            ),
            AdaptiveSegmentedButtonSegment(
              value: TripVisibility.friends,
              label: Text(loc.visibilityFriends),
            ),
            AdaptiveSegmentedButtonSegment(
              value: TripVisibility.private,
              label: Text(loc.visibilityPrivate),
            ),
          ],
          selectedValue: model.visibility,
          onChanged: model.setVisibility,
        ),
      ],
    );
  }
}
