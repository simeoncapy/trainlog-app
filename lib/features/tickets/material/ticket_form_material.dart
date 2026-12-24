import 'package:currency_picker/currency_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/tickets/ticket_actions.dart';
import 'package:trainlog_app/features/tickets/ticket_form.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/trip_form/currency_button.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';
import 'package:trainlog_app/widgets/user_lists/material/form_save_page.dart';
import 'package:trainlog_app/widgets/user_lists/material/tile_card.dart';

/// The ticket form on Android, a page. Only the fields of the chosen kind are
/// shown.
class TicketFormMaterial extends StatefulWidget {
  const TicketFormMaterial({super.key});

  @override
  State<TicketFormMaterial> createState() => _TicketFormMaterialState();
}

class _TicketFormMaterialState extends State<TicketFormMaterial> {
  Future<void> _save(TicketFormController form) async {
    final done = await form.save();
    if (!mounted) return;
    done
        ? Navigator.of(context).pop(form.savedId)
        : showUserListFailure(context, form);
  }

  void _pickCurrency(TicketFormController form) {
    final accepted = context.read<TrainlogProvider>().availableCurrencies;
    showCurrencyPicker(
      context: context,
      showFlag: true,
      showCurrencyName: true,
      currencyFilter: accepted.isEmpty ? null : accepted,
      onSelect: (currency) => form.currency = currency.code,
    );
  }

  Widget _text(String text, {bool muted = false}) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: muted ? theme.colorScheme.onSurfaceVariant : null,
      ),
    );
  }

  Widget _help(String text) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );

  Widget _clearButton(VoidCallback onPressed) => IconButton(
    icon: const Icon(Icons.close, size: 20),
    tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
    onPressed: onPressed,
  );

  Widget _date(
    String label,
    DateTime? value,
    ValueChanged<DateTime?> onChanged, {
    bool optional = true,
    DateTime? startAt,
  }) => TripFormValueTile(
    icon: Icons.event,
    label: label,
    hasValue: value != null,
    value: _text(
      value == null
          ? AppLocalizations.of(context)!.addTripDurationNotSet
          : formatDateTime(context, value, hasTime: false),
      muted: value == null,
    ),
    trailing: optional && value != null
        ? _clearButton(() => onChanged(null))
        : null,
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: value ?? startAt ?? DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime(2500),
      );
      if (picked != null) onChanged(picked);
    },
  );

  Widget _name(
    IconData icon,
    String label,
    String? value,
    Future<String?> Function() pick,
    ValueChanged<String?> onChanged,
  ) => TripFormValueTile(
    icon: icon,
    label: label,
    hasValue: value != null,
    value: _text(
      value ?? AppLocalizations.of(context)!.ticketNone,
      muted: value == null,
    ),
    trailing: value == null ? null : _clearButton(() => onChanged(null)),
    onTap: () async {
      final picked = await pick();
      if (picked != null) onChanged(picked);
    },
  );

  Widget _names(
    List<String> values,
    String Function(String value) label,
    Future<String?> Function() pick,
    ValueChanged<List<String>> onChanged,
  ) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final value in values)
        InputChip(
          label: Text(label(value)),
          onDeleted: () => onChanged([
            for (final v in values)
              if (v != value) v,
          ]),
        ),
      ActionChip(
        avatar: const Icon(Icons.add, size: 18),
        label: Text(AppLocalizations.of(context)!.tripsSearchFilterAdd),
        onPressed: () async {
          final picked = await pick();
          if (picked != null && !values.contains(picked)) {
            onChanged([...values, picked]);
          }
        },
      ),
    ],
  );

  Widget _number(
    IconData icon,
    String label,
    String value,
    ValueChanged<String> onChanged, {
    Key? key,
    bool isPrice = false,
    Widget? trailing,
  }) => _NumberTile(
    key: key,
    icon: icon,
    label: label,
    initialValue: value,
    onChanged: onChanged,
    isPrice: isPrice,
    trailing: trailing,
  );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final form = context.watch<TicketFormController>();
    final isGroup = form.mode == TicketFormMode.editGroup;
    final error = form.errorText(loc);

    return FormSavePage(
      title: form.title(loc),
      isSaving: form.isBusy,
      onSave: form.canSave ? () => _save(form) : null,
      children: [
        TripFormCard(
          children: [
            TripFormFieldTile(
              key: const ValueKey('ticket-name'),
              icon: AdaptiveIcons.tickets,
              label: loc.nameField,
              initialValue: form.name,
              onChanged: (v) => form.name = v,
            ),
            _name(
              Icons.business,
              loc.operator,
              form.operator,
              () => pickOperator(context),
              (v) => form.operator = v,
            ),
            _name(
              Icons.sell_outlined,
              loc.ticketBrand,
              form.product,
              () => pickBrand(context, form),
              (v) => form.product = v,
            ),
          ],
        ),
        _help(form.hasMixedFields ? loc.ticketEditAllHelp : loc.ticketBrandHelp),
        if (!isGroup) ..._singleFields(loc, form),
        const SizedBox(height: 20),
        TripFormSectionLabel(loc.ticketAlsoValidWith),
        const SizedBox(height: 8),
        _names(
          form.secondaryOperators,
          (name) => name,
          () => pickOperator(context),
          (v) => form.secondaryOperators = v,
        ),
        const SizedBox(height: 20),
        TripFormSectionLabel(loc.tripsSearchFilterCountries),
        const SizedBox(height: 8),
        _names(
          form.countryCodes,
          (code) {
            final country = countryDetailOf(code, context);
            return '${country.emoji} ${country.name}';
          },
          () => pickCountry(context),
          (v) => form.countryCodes = v,
        ),
        if (!isGroup) ...[
          const SizedBox(height: 20),
          TripFormSectionLabel(loc.addTripNotes),
          const SizedBox(height: 8),
          TripFormNotesCard(
            initialValue: form.notes,
            onChanged: (v) => form.notes = v,
          ),
        ],
        if (error != null) ...[const SizedBox(height: 12), _help(error)],
      ],
    );
  }

  List<Widget> _singleFields(AppLocalizations loc, TicketFormController form) =>
      [
        const SizedBox(height: 20),
        TripFormCard(
          children: [
            _number(
              Icons.payments_outlined,
              loc.addTripPrice,
              form.priceText,
              (v) => form.priceText = v,
              key: const ValueKey('ticket-price'),
              isPrice: true,
              trailing: CurrencyButton(
                code: form.currency ?? '—',
                onTap: () => _pickCurrency(form),
              ),
            ),
            _date(
              loc.addTripPurchaseDate,
              form.purchasingDate,
              (v) => form.purchasingDate = v!,
              optional: false,
            ),
          ],
        ),
        const SizedBox(height: 20),
        TripFormSectionLabel(loc.ticketValidityTitle),
        const SizedBox(height: 8),
        AdaptiveSegmentedButton.build<TicketKind>(
          context: context,
          segments: [
            for (final kind in TicketKind.values)
              AdaptiveSegmentedButtonSegment(
                value: kind,
                label: Text(kind.label(loc)),
              ),
          ],
          selectedValue: form.kind,
          onChanged: (kind) => form.kind = kind,
        ),
        const SizedBox(height: 12),
        ...switch (form.kind) {
          TicketKind.single => [
            TripFormCard(
              children: [
                _date(
                  loc.ticketValidOn,
                  form.validOn,
                  (v) => form.validOn = v,
                ),
              ],
            ),
          ],
          TicketKind.pass => _passFields(loc, form),
          TicketKind.clippingCard => [
            TripFormCard(
              children: [
                _number(
                  Icons.confirmation_number_outlined,
                  loc.ticketUses,
                  form.usesText,
                  (v) => form.usesText = v,
                  key: const ValueKey('ticket-uses'),
                ),
                _number(
                  Icons.timer_outlined,
                  loc.ticketUseMinutes,
                  form.useMinutesText,
                  (v) => form.useMinutesText = v,
                ),
                _date(
                  loc.ticketValidUntil,
                  form.cardUntil,
                  (v) => form.cardUntil = v,
                ),
              ],
            ),
            _help(loc.ticketUseMinutesHelp),
          ],
        },
      ];

  List<Widget> _passFields(AppLocalizations loc, TicketFormController form) {
    final next = form.nextPeriod;
    return [
      Wrap(
        spacing: 8,
        children: [
          for (final length in PassLength.values)
            ActionChip(
              label: Text(length.label(loc)),
              onPressed: () => form.setLength(length),
            ),
        ],
      ),
      const SizedBox(height: 8),
      TileCard(
        children: [
          _date(
            loc.ticketValidFrom,
            form.validFrom,
            (v) => form.validFrom = v,
          ),
          _date(
            loc.ticketValidUntil,
            form.validUntil,
            (v) => form.validUntil = v,
            startAt: form.validFrom,
          ),
          SwitchListTile(
            title: Text(loc.ticketAutoRenew),
            value: form.autoRenew,
            onChanged: form.canAutoRenew ? (v) => form.autoRenew = v : null,
          ),
        ],
      ),
      _help(
        next != null
            ? loc.ticketNextPeriod(
                formatDateRange(context, next.from, next.until),
              )
            : form.isTooShortToRenew
            ? loc.ticketAutoRenewTooShort
            : loc.ticketAutoRenewHelp,
      ),
    ];
  }
}

/// A number typed in a line of a card, filled once with [initialValue].
class _NumberTile extends StatefulWidget {
  const _NumberTile({
    super.key,
    required this.icon,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    required this.isPrice,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool isPrice;
  final Widget? trailing;

  @override
  State<_NumberTile> createState() => _NumberTileState();
}

class _NumberTileState extends State<_NumberTile> {
  late final _text = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TripFormValueTile(
    icon: widget.icon,
    label: widget.label,
    hasValue: _text.text.isNotEmpty,
    trailing: widget.trailing,
    value: TextField(
      controller: _text,
      keyboardType: TextInputType.numberWithOptions(decimal: widget.isPrice),
      inputFormatters: [if (widget.isPrice) DecimalTextInputFormatter()],
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      decoration: const InputDecoration(
        isCollapsed: true,
        filled: false,
        hintText: '0',
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
      onChanged: widget.onChanged,
    ),
  );
}
