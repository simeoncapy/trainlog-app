import 'package:flutter/cupertino.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/energy_type.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/settings/settings_controller.dart';
import 'package:trainlog_app/features/tickets/trip_tickets_field.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/ui/cupertino/glass_search_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/cupertino/glass_date_popover.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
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
  @override
  void initState() {
    super.initState();
    final trainlog = context.read<TrainlogProvider>();
    context.read<AddTripWizardController>().prepareTicketDefaults(
      defaultCurrency: context.read<SettingsProvider>().currency,
      fetchAccountSettings: trainlog.fetchAccountSettings,
      visibilitySettingKey: SettingsController.accountSettingsKeyVisibility,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return AddTripStepPage(
      title: loc.addTripTicketExtrasTitle,
      children: [
        TicketFieldsCupertino(
          ticketTitle: '${loc.addTripTicketTitle} (${loc.addTripOptional})',
        ),
      ],
    );
  }
}

/// The ticket groups of a trip form, iOS, shared by the add wizard, the
/// edit page and the Geolog note: price (with the currency as a compact
/// button) and purchase date in one inset group, then energy and, when
/// [showVisibility], visibility as text-only segmented controls. They write
/// straight into the [TripFormModel] above; the caller seeds its defaults.
class TicketFieldsCupertino extends StatefulWidget {
  const TicketFieldsCupertino({
    super.key,
    required this.ticketTitle,
    this.showVisibility = true,
    this.showTickets = true,
    this.defaultCurrency,
  });

  /// Title of the price group.
  final String ticketTitle;

  final bool showVisibility;

  /// Not on a Geolog note: tickets are chosen when the trip is created.
  final bool showTickets;

  /// The currency shown when the form has none yet; seeding it is not an
  /// edit. The wizard seeds its own defaults and leaves this null.
  final String? defaultCurrency;

  @override
  State<TicketFieldsCupertino> createState() => _TicketFieldsCupertinoState();
}

class _TicketFieldsCupertinoState extends State<TicketFieldsCupertino> {
  late final TextEditingController _price;

  @override
  void initState() {
    super.initState();
    final model = context.read<TripFormModel>();
    final trainlog = context.read<TrainlogProvider>();
    _price = TextEditingController(text: model.price?.toString() ?? '');
    final currency = widget.defaultCurrency;
    if (currency != null) {
      model.initCurrencyCode(model.currencyCode ?? currency);
    }
    if (trainlog.availableCurrencies.isEmpty) {
      trainlog.reloadAvailableCurrencies();
    }
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  /// The currencies Trainlog accepts (all of them until the list is
  /// loaded), searched by code or name, each with its flag, as the Android
  /// picker; in the glass search above the keyboard.
  Future<void> _pickCurrency(TripFormModel model) async {
    final accepted = context.read<TrainlogProvider>().availableCurrencies;
    final all = CurrencyService().getAll();
    final offered = accepted.isEmpty
        ? all
        : all.where((c) => accepted.contains(c.code)).toList();
    final picked = await showGlassSearchPage<Currency>(
      context,
      placeholder: MaterialLocalizations.of(context).searchFieldLabel,
      search: (query) {
        final q = query.trim().toLowerCase();
        if (q.isEmpty) return offered;
        return offered
            .where(
              (c) =>
                  c.code.toLowerCase().contains(q) ||
                  c.name.toLowerCase().contains(q),
            )
            .toList();
      },
      title: (c) => c.name,
      subtitle: (c) => '${c.code} · ${c.symbol}',
      leading: (c) => CurrencyFlag(currency: c),
    );
    if (picked != null) setState(() => model.currencyCode = picked.code);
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showTickets) const TripTicketsField(),
        AddTripSectionTitle(widget.ticketTitle),
        AppGroupedSection(
          children: [
            AppListTile.form(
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
                      onChanged: model.setPriceText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassDateButton(
                    key: const ValueKey('ticket-currency'),
                    text: _currencyLabel(model.currencyCode),
                    isSet: true,
                    tinted: false,
                    onTap: () => _pickCurrency(model),
                  ),
                ],
              ),
            ),
            AppListTile.form(
              title: loc.addTripPurchaseDate,
              trailing: GlassDateButton(
                text: purchase == null
                    ? loc.addTripDurationNotSet
                    : formatDateTime(context, purchase, hasTime: false),
                isSet: purchase != null,
                tinted: false,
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
        if (widget.showVisibility) ...[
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
      ],
    );
  }
}

/// "🇪🇺 EUR": the currency's flag (an emoji when it has one) and its code.
String _currencyLabel(String? code) {
  if (code == null || code.isEmpty) return '—';
  final currency = CurrencyService().findByCode(code);
  final flag = currency?.flag;
  if (currency == null || flag == null || currency.isFlagImage) return code;
  return '${CurrencyUtils.currencyToEmoji(currency)} $code';
}

/// A currency's flag, as the currency picker draws it: an emoji, or the
/// package's image for the currencies of several countries.
class CurrencyFlag extends StatelessWidget {
  const CurrencyFlag({super.key, required this.currency});

  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final flag = currency.flag;
    if (flag == null || currency.isFlagImage) {
      return Image.asset(
        'lib/src/res/${flag ?? 'no_flag.png'}',
        package: 'currency_picker',
        width: 27,
      );
    }
    return Text(
      CurrencyUtils.currencyToEmoji(currency),
      style: TextStyle(
        fontSize: Theme.of(context).textTheme.headlineSmall?.fontSize,
      ),
    );
  }
}
