import 'package:currency_picker/currency_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/tickets/ticket_actions.dart';
import 'package:trainlog_app/features/tickets/ticket_form.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/details_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/ticket_step_cupertino.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_search_pick.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_switch.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/cupertino/glass_date_popover.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/number_formatter.dart';

/// The ticket form on iOS, in a form sheet. Only the fields of the chosen
/// kind are shown.
class TicketFormCupertino extends StatefulWidget {
  const TicketFormCupertino({super.key});

  @override
  State<TicketFormCupertino> createState() => _TicketFormCupertinoState();
}

class _TicketFormCupertinoState extends State<TicketFormCupertino> {
  @override
  void initState() {
    super.initState();
    final trainlog = context.read<TrainlogProvider>();
    if (trainlog.availableCurrencies.isEmpty) {
      trainlog.reloadAvailableCurrencies();
    }
  }

  Future<void> _save(TicketFormController form) async {
    final done = await form.save();
    if (!mounted) return;
    done
        ? Navigator.of(context).pop(form.savedId)
        : showUserListFailure(context, form);
  }

  Future<void> _pickCurrency(TicketFormController form) async {
    final accepted = context.read<TrainlogProvider>().availableCurrencies;
    final offered = [
      for (final c in CurrencyService().getAll())
        if (accepted.isEmpty || accepted.contains(c.code)) c,
    ];
    final picked = await showAdaptiveSearchPick<Currency>(
      context,
      placeholder: MaterialLocalizations.of(context).searchFieldLabel,
      search: (query) {
        final q = query.trim().toLowerCase();
        return [
          for (final c in offered)
            if (c.code.toLowerCase().contains(q) ||
                c.name.toLowerCase().contains(q))
              c,
        ];
      },
      title: (c) => '${c.code} · ${c.name}',
      leading: (c) => CurrencyFlag(currency: c),
    );
    if (picked != null) form.currency = picked.code;
  }

  Widget _dateRow(
    String title,
    DateTime? value,
    ValueChanged<DateTime?> onChanged, {
    bool optional = true,
    DateTime? startAt,
  }) {
    final loc = AppLocalizations.of(context)!;
    return AppListTile.form(
      title: title,
      trailing: GlassDateButton(
        text: value == null
            ? loc.addTripDurationNotSet
            : formatDateTime(context, value, hasTime: false),
        isSet: value != null,
        tinted: false,
        onTap: () async {
          final picked = await showGlassDatePopover(
            context,
            initial: value ?? startAt ?? DateTime.now(),
            minimum: DateTime(1900),
          );
          if (picked != null) onChanged(picked);
        },
        onClear: !optional || value == null ? null : () => onChanged(null),
      ),
    );
  }

  Widget _numberRow(
    String title,
    String value,
    ValueChanged<String> onChanged, {
    Key? key,
    String placeholder = '0',
  }) => AppListTile.form(
    title: title,
    trailing: SizedBox(
      width: 90,
      child: _EndField(
        key: key,
        initialValue: value,
        placeholder: placeholder,
        keyboardType: TextInputType.number,
        onChanged: onChanged,
      ),
    ),
  );

  /// A field holding one name, with a ✕ once it has one.
  Widget _nameRow(
    String title,
    String? value,
    Future<String?> Function() pick,
    ValueChanged<String?> onChanged,
  ) => AppListTile.form(
    title: title,
    onTap: () async {
      final picked = await pick();
      if (picked != null) onChanged(picked);
    },
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppDisclosure(
          value: value ?? AppLocalizations.of(context)!.ticketNone,
          maxWidthFactor: 0.45,
        ),
        if (value != null) _RemoveButton(onPressed: () => onChanged(null)),
      ],
    ),
  );

  /// A field holding several names: a row each, then "Add".
  Widget _namesSection(
    List<String> values,
    String Function(String value) label,
    Future<String?> Function() pick,
    ValueChanged<List<String>> onChanged,
  ) => AppGroupedSection(
    children: [
      for (final value in values)
        AppListTile.form(
          title: label(value),
          trailing: _RemoveButton(
            onPressed: () => onChanged([
              for (final v in values)
                if (v != value) v,
            ]),
          ),
        ),
      AppListTile.form(
        title: AppLocalizations.of(context)!.tripsSearchFilterAdd,
        leading: Icon(
          CupertinoIcons.add_circled,
          color: CupertinoTheme.of(context).primaryColor,
        ),
        onTap: () async {
          final picked = await pick();
          if (picked != null && !values.contains(picked)) {
            onChanged([...values, picked]);
          }
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final form = context.watch<TicketFormController>();
    final isGroup = form.mode == TicketFormMode.editGroup;
    final error = form.errorText(loc);

    return GlassFormSheet(
      title: form.title(loc),
      saveLabel: loc.editPathSaveButton,
      isSaving: form.isBusy,
      onSave: form.canSave ? () => _save(form) : null,
      children: [
        const SizedBox(height: 12),
        AppGroupedSection(
          children: [
            AddTripTextRow(
              key: const ValueKey('ticket-name'),
              placeholder: loc.nameField,
              initialValue: form.name,
              onChanged: (v) => form.name = v,
            ),
            _nameRow(
              loc.operator,
              form.operator,
              () => pickOperator(context),
              (v) => form.operator = v,
            ),
            _nameRow(
              loc.ticketBrand,
              form.product,
              () => pickBrand(context, form),
              (v) => form.product = v,
            ),
          ],
        ),
        AddTripFootnote(
          form.hasMixedFields ? loc.ticketEditAllHelp : loc.ticketBrandHelp,
        ),
        if (!isGroup) ..._singleFields(loc, form),
        AddTripSectionTitle(loc.ticketAlsoValidWith),
        _namesSection(
          form.secondaryOperators,
          (name) => name,
          () => pickOperator(context),
          (v) => form.secondaryOperators = v,
        ),
        AddTripSectionTitle(loc.tripsSearchFilterCountries),
        _namesSection(
          form.countryCodes,
          (code) {
            final country = countryDetailOf(code, context);
            return '${country.emoji} ${country.name}';
          },
          () => pickCountry(context),
          (v) => form.countryCodes = v,
        ),
        if (!isGroup) ...[
          AddTripSectionTitle(loc.addTripNotes),
          AppGroupedSection(
            children: [
              AddTripTextRow(
                placeholder: loc.addTripNotes,
                initialValue: form.notes,
                minLines: 3,
                onChanged: (v) => form.notes = v,
              ),
            ],
          ),
        ],
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AddTripFootnote(error),
          ),
      ],
    );
  }

  List<Widget> _singleFields(AppLocalizations loc, TicketFormController form) =>
      [
        const SizedBox(height: 20),
        AppGroupedSection(
          children: [
            AppListTile.form(
              title: loc.addTripPrice,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 100,
                    child: _EndField(
                      key: const ValueKey('ticket-price'),
                      initialValue: form.priceText,
                      placeholder: '0',
                      isPrice: true,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (v) => form.priceText = v,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassDateButton(
                    text: form.currency ?? '—',
                    isSet: true,
                    tinted: false,
                    onTap: () => _pickCurrency(form),
                  ),
                ],
              ),
            ),
            _dateRow(
              loc.addTripPurchaseDate,
              form.purchasingDate,
              (v) => form.purchasingDate = v!,
              optional: false,
            ),
          ],
        ),
        AddTripSectionTitle(loc.ticketValidityTitle),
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
            AppGroupedSection(
              children: [
                _dateRow(
                  loc.ticketValidOn,
                  form.validOn,
                  (v) => form.validOn = v,
                ),
              ],
            ),
          ],
          TicketKind.pass => _passFields(loc, form),
          TicketKind.clippingCard => [
            AppGroupedSection(
              children: [
                _numberRow(
                  loc.ticketUses,
                  form.usesText,
                  (v) => form.usesText = v,
                  key: const ValueKey('ticket-uses'),
                ),
                _numberRow(
                  loc.ticketUseMinutes,
                  form.useMinutesText,
                  (v) => form.useMinutesText = v,
                  placeholder: '—',
                ),
                _dateRow(
                  loc.ticketValidUntil,
                  form.cardUntil,
                  (v) => form.cardUntil = v,
                ),
              ],
            ),
            AddTripFootnote(loc.ticketUseMinutesHelp),
          ],
        },
      ];

  List<Widget> _passFields(AppLocalizations loc, TicketFormController form) {
    final next = form.nextPeriod;
    return [
      AppGroupedSection(
        children: [
          _dateRow(
            loc.ticketValidFrom,
            form.validFrom,
            (v) => form.validFrom = v,
          ),
          _dateRow(
            loc.ticketValidUntil,
            form.validUntil,
            (v) => form.validUntil = v,
            startAt: form.validFrom,
          ),
          AppListTile.form(
            title: loc.ticketAutoRenew,
            trailing: AdaptiveSwitch(
              value: form.autoRenew,
              onChanged: form.canAutoRenew ? (v) => form.autoRenew = v : null,
            ),
          ),
        ],
      ),
      AddTripFootnote(
        next != null
            ? loc.ticketNextPeriod(
                formatDateRange(context, next.from, next.until),
              )
            : form.isTooShortToRenew
            ? loc.ticketAutoRenewTooShort
            : loc.ticketAutoRenewHelp,
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final length in PassLength.values)
            FilterCapsule(
              label: length.label(loc),
              selected: false,
              onTap: () => form.setLength(length),
            ),
        ],
      ),
    ];
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: const EdgeInsets.only(left: 8),
    minimumSize: const Size(32, 32),
    onPressed: onPressed,
    child: Icon(
      CupertinoIcons.xmark_circle_fill,
      size: 22,
      color: CupertinoColors.tertiaryLabel.resolveFrom(context),
      semanticLabel: MaterialLocalizations.of(context).deleteButtonTooltip,
    ),
  );
}

/// A borderless field at the end of a form row, filled once with
/// [initialValue].
class _EndField extends StatefulWidget {
  const _EndField({
    super.key,
    required this.initialValue,
    required this.placeholder,
    required this.keyboardType,
    required this.onChanged,
    this.isPrice = false,
  });

  final String initialValue;
  final String placeholder;
  final TextInputType keyboardType;
  final ValueChanged<String> onChanged;
  final bool isPrice;

  @override
  State<_EndField> createState() => _EndFieldState();
}

class _EndFieldState extends State<_EndField> {
  late final _text = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CupertinoTextField.borderless(
    controller: _text,
    placeholder: widget.placeholder,
    textAlign: TextAlign.end,
    padding: const EdgeInsets.symmetric(vertical: 6),
    keyboardType: widget.keyboardType,
    inputFormatters: [if (widget.isPrice) DecimalTextInputFormatter()],
    onChanged: widget.onChanged,
  );
}
