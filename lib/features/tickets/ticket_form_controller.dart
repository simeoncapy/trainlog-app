import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/data/ticket_period.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';
import 'package:trainlog_app/core/services/api/tickets_api.dart';

enum TicketFormMode {
  create,
  edit,

  /// A new ticket following on from another one.
  renew,

  /// What all the tickets of a group share.
  editGroup,
}

/// The lengths of pass offered in one tap.
enum PassLength { oneDay, sevenDays, oneMonth, oneYear }

/// Why the form cannot be saved yet.
enum TicketFormError { name, price, currency, period, uses }

/// The ticket form. The kind chosen decides which dates are asked for and
/// sent; those typed for another kind come back when it is chosen again.
class TicketFormController extends UserListController {
  TicketFormController(
    this._tickets, {
    this.mode = TicketFormMode.create,
    Ticket? ticket,
    this.group,
    String? defaultCurrency,
    DateTime? today,
  }) : _source = ticket,
       today = _dayOf(today ?? DateTime.now()),
       super(_tickets) {
    _fill(ticket, defaultCurrency);
  }

  final TicketsProvider _tickets;
  final TicketFormMode mode;
  final TicketGroup? group;
  final DateTime today;
  final Ticket? _source;

  String _name = '';
  String _priceText = '';
  String? _currency;
  DateTime? _purchasingDate;
  TicketKind _kind = TicketKind.single;
  DateTime? _validOn;
  DateTime? _validFrom;
  DateTime? _validUntil;
  DateTime? _cardUntil;
  String _usesText = '';
  String _useMinutesText = '';
  bool _autoRenew = false;
  String? _product;
  String? _operator;
  List<String> _secondaryOperators = const [];
  List<String> _countryCodes = const [];
  String _notes = '';
  final Set<String> _changed = {};

  void _fill(Ticket? ticket, String? defaultCurrency) {
    _currency =
        ticket?.currency ?? _tickets.list.userCurrency ?? defaultCurrency;
    _purchasingDate = today;
    if (ticket == null) return;
    final group = this.group;
    if (mode == TicketFormMode.editGroup && group != null) {
      final mixed = group.mixedFields;
      _name = group.hasMixedNames ? '' : ticket.name;
      _product = mixed.contains('product') ? null : ticket.product;
      _operator = mixed.contains('operator') ? null : ticket.operator;
      _secondaryOperators = mixed.contains('secondary_operators')
          ? const []
          : ticket.secondaryOperators;
      _countryCodes = mixed.contains('active_countries')
          ? const []
          : ticket.countryCodes;
      return;
    }
    _name = ticket.name;
    _priceText = _plain(ticket.price);
    _kind = ticket.kind;
    _usesText = ticket.uses?.toString() ?? '';
    _useMinutesText = ticket.useMinutes?.toString() ?? '';
    _autoRenew = ticket.autoRenew;
    _product = ticket.product;
    _operator = ticket.operator;
    _secondaryOperators = ticket.secondaryOperators;
    _countryCodes = ticket.countryCodes;
    if (mode == TicketFormMode.edit) {
      _purchasingDate = ticket.purchasingDate ?? today;
      _validOn = ticket.validOn;
      _notes = ticket.notes ?? '';
      if (_kind == TicketKind.clippingCard) {
        _cardUntil = ticket.validUntil;
      } else {
        _validFrom = ticket.validFrom;
        _validUntil = ticket.validUntil;
      }
    } else if (_kind == TicketKind.pass) {
      final from = ticket.validFrom, until = ticket.validUntil;
      if (from != null && until != null) {
        final next = TicketPeriod(
          from,
          until,
        ).next(today: today, minRenewDays: _tickets.list.minRenewDays);
        _validFrom = next.from;
        _validUntil = next.until;
      }
    }
  }

  String get name => _name;
  set name(String value) => _set(() => _name = value);

  /// As typed: a dot or a comma for the decimals.
  String get priceText => _priceText;
  set priceText(String value) => _set(() => _priceText = value);

  double? get price {
    final value = double.tryParse(_priceText.trim().replaceAll(',', '.'));
    return value != null && value.isFinite && value >= 0 ? value : null;
  }

  String? get currency => _currency;
  set currency(String? value) => _set(() => _currency = value);

  DateTime get purchasingDate => _purchasingDate ?? today;
  set purchasingDate(DateTime value) =>
      _set(() => _purchasingDate = _dayOf(value));

  TicketKind get kind => _kind;
  set kind(TicketKind value) => _set(() => _kind = value);

  /// The day of a single ticket.
  DateTime? get validOn => _validOn;
  set validOn(DateTime? value) => _set(() => _validOn = value);

  DateTime? get validFrom => _validFrom;
  set validFrom(DateTime? value) => _set(() => _validFrom = value);
  DateTime? get validUntil => _validUntil;
  set validUntil(DateTime? value) => _set(() => _validUntil = value);

  /// The last day of a clipping card.
  DateTime? get cardUntil => _cardUntil;
  set cardUntil(DateTime? value) => _set(() => _cardUntil = value);

  String get usesText => _usesText;
  set usesText(String value) => _set(() => _usesText = value);
  String get useMinutesText => _useMinutesText;
  set useMinutesText(String value) => _set(() => _useMinutesText = value);

  String? get product => _product;
  set product(String? value) => _setShared('product', () => _product = value);
  String? get operator => _operator;
  set operator(String? value) =>
      _setShared('operator', () => _operator = value);
  List<String> get secondaryOperators => _secondaryOperators;
  set secondaryOperators(List<String> value) =>
      _setShared('secondary_operators', () => _secondaryOperators = value);
  List<String> get countryCodes => _countryCodes;
  set countryCodes(List<String> value) =>
      _setShared('active_countries', () => _countryCodes = value);

  /// The brands to choose from; asked for once.
  Future<List<String>> loadBrands() => _brands ??= _tickets.brands();
  Future<List<String>>? _brands;

  String get notes => _notes;
  set notes(String value) => _set(() => _notes = value);

  /// Sets the dates of a pass of [length] from its first day, or from today.
  void setLength(PassLength length) => _set(() {
    final from = _validFrom ?? today;
    final period = switch (length) {
      PassLength.oneDay => TicketPeriod.days(from, 1),
      PassLength.sevenDays => TicketPeriod.days(from, 7),
      PassLength.oneMonth => TicketPeriod.months(from, 1),
      PassLength.oneYear => TicketPeriod.months(from, 12),
    };
    _validFrom = period.from;
    _validUntil = period.until;
  });

  TicketPeriod? get _period {
    final from = _validFrom, until = _validUntil;
    if (_kind != TicketKind.pass || from == null || until == null) return null;
    return until.isBefore(from) ? null : TicketPeriod(from, until);
  }

  /// Only a pass of a month or more renews itself.
  bool get canAutoRenew =>
      _period?.monthsFor(_tickets.list.minRenewDays) != null;

  /// The pass is dated, but too short to renew itself.
  bool get isTooShortToRenew => _period != null && !canAutoRenew;

  bool get autoRenew => _autoRenew && canAutoRenew;
  set autoRenew(bool value) => _set(() => _autoRenew = value);

  /// The period the first renewal will take.
  TicketPeriod? get nextPeriod {
    final period = _period;
    if (!autoRenew || period == null) return null;
    final months = period.monthsFor(_tickets.list.minRenewDays)!;
    // From the first one's day of the month, whenever this one ended.
    return TicketPeriod(
      TicketPeriod.addMonths(period.from, months),
      TicketPeriod.addDays(
        TicketPeriod.addMonths(period.from, 2 * months),
        -1,
      ),
    );
  }

  /// "Edit all" of tickets that differ: the empty fields are left alone.
  bool get hasMixedFields =>
      group != null && (group!.mixedFields.isNotEmpty || group!.hasMixedNames);

  int? get _uses => _positive(_usesText);

  /// What is missing or wrong; null when the form can be saved.
  TicketFormError? get error {
    if (mode == TicketFormMode.editGroup) {
      return _name.trim().isEmpty && !(group?.hasMixedNames ?? false)
          ? TicketFormError.name
          : null;
    }
    if (_name.trim().isEmpty) return TicketFormError.name;
    if (price == null) return TicketFormError.price;
    if (_currency?.isNotEmpty != true) return TicketFormError.currency;
    switch (_kind) {
      case TicketKind.single:
        break;
      case TicketKind.pass:
        // One date is enough: a pass may have no known start or end.
        final from = _validFrom, until = _validUntil;
        if (from == null && until == null) return TicketFormError.period;
        if (from != null && until != null && until.isBefore(from)) {
          return TicketFormError.period;
        }
      case TicketKind.clippingCard:
        if (_uses == null) return TicketFormError.uses;
        if (_useMinutesText.trim().isNotEmpty &&
            _positive(_useMinutesText) == null) {
          return TicketFormError.uses;
        }
    }
    return null;
  }

  bool get canSave => !isBusy && error == null;

  /// The ticket saved, once [save] succeeded.
  int? get savedId => _savedId;
  int? _savedId;

  Future<bool> save() async {
    if (error != null) return false;
    return run(() async {
      if (mode == TicketFormMode.editGroup) {
        final uid = _source!.uid;
        await _tickets.saveGroup(uid, groupDraft);
        _savedId = uid;
      } else {
        _savedId = await _tickets.save(draft);
      }
    });
  }

  TicketGroupDraft get groupDraft => TicketGroupDraft(
    name: _name.trim().isEmpty ? null : _name.trim(),
    changed: {..._changed},
    product: _product,
    operator: _operator,
    secondaryOperators: _secondaryOperators,
    countryCodes: _countryCodes,
  );

  TicketDraft get draft {
    final isPass = _kind == TicketKind.pass;
    final isCard = _kind == TicketKind.clippingCard;
    return TicketDraft(
      uid: mode == TicketFormMode.edit ? _source?.uid : null,
      name: _name.trim(),
      price: price!,
      currency: _currency!,
      purchasingDate: purchasingDate,
      validOn: _kind == TicketKind.single ? _validOn : null,
      validFrom: isPass
          ? _validFrom
          // A card bought on the website may have a first day; keep it.
          : isCard && mode == TicketFormMode.edit
          ? _source?.validFrom
          : null,
      validUntil: isPass
          ? _validUntil
          : isCard
          ? _cardUntil
          : null,
      uses: isCard ? _uses : null,
      useMinutes: isCard ? _positive(_useMinutesText) : null,
      autoRenew: autoRenew,
      product: _product,
      operator: _operator,
      secondaryOperators: _secondaryOperators,
      countryCodes: _countryCodes,
      notes: _notes.trim().isEmpty ? null : _notes.trim(),
    );
  }

  void _set(void Function() change) {
    change();
    notify();
  }

  void _setShared(String column, void Function() change) => _set(() {
    change();
    _changed.add(column);
  });

  static int? _positive(String text) {
    final value = int.tryParse(text.trim());
    return value != null && value > 0 ? value : null;
  }

  static String _plain(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toString();

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
}
