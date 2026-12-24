import 'package:trainlog_app/utils/json_utils.dart';

/// The kinds of ticket. The server does not store them: they follow from the
/// fields that are filled in.
enum TicketKind {
  /// For one journey, on a given day or not.
  single,

  /// Valid over a period.
  pass,

  /// A number of uses.
  clippingCard,
}

/// Where a ticket is in its life, as the server works it out.
enum TicketState {
  valid,

  /// Has no dates and is switched on.
  active,
  upcoming,

  /// Has no dates and is switched off.
  inactive,
  expired,

  /// A clipping card with no use left.
  used;

  static TicketState parse(Object? raw) =>
      values.where((s) => s.name == raw).firstOrNull ?? inactive;

  /// Can still be, or will be, travelled with.
  bool get isLive => switch (this) {
    valid || active || upcoming => true,
    inactive || expired || used => false,
  };
}

class Ticket {
  const Ticket({
    required this.uid,
    required this.name,
    required this.price,
    required this.currency,
    this.state = TicketState.active,
    this.userPrice,
    this.purchasingDate,
    this.validFrom,
    this.validUntil,
    this.validOn,
    this.uses,
    this.useMinutes,
    this.used = 0,
    this.autoRenew = false,
    this.elapsed,
    this.operator,
    this.secondaryOperators = const [],
    this.product,
    this.logo,
    this.countryCodes = const [],
    this.notes,
    this.length = 0,
    this.pricePerTrip,
    this.tripCount = 0,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    uid: jsonInt(json['uid'])!,
    name: json['name'] as String,
    price: jsonDouble(json['price']) ?? 0,
    currency: json['currency'] as String,
    state: TicketState.parse(json['state']),
    userPrice: jsonDouble(json['user_price']),
    purchasingDate: jsonDate(json['purchasing_date']),
    validFrom: jsonDate(json['valid_from']),
    validUntil: jsonDate(json['valid_until']),
    validOn: jsonDate(json['valid_on']),
    uses: jsonInt(json['uses']),
    useMinutes: jsonInt(json['use_minutes']),
    used: jsonInt(json['used']) ?? 0,
    autoRenew: json['auto_renew'] == true,
    elapsed: jsonInt(json['elapsed']),
    operator: jsonText(json['operator']),
    secondaryOperators: _names(json['secondary_operators']),
    product: jsonText(json['product']),
    logo: jsonText(json['logo']),
    countryCodes: _names(json['active_countries']),
    notes: jsonText(json['notes']),
    length: (jsonDouble(json['km']) ?? 0) * 1000,
    pricePerTrip: jsonDouble(json['per_trip']),
    tripCount: jsonInt(json['trip_count']) ?? 0,
  );

  final int uid;
  final String name;
  final double price;
  final String currency;
  final TicketState state;

  /// [price] in the user's currency; null when it has no rate.
  final double? userPrice;
  final DateTime? purchasingDate;

  /// The period of a pass; a clipping card may have a [validUntil] too.
  final DateTime? validFrom;
  final DateTime? validUntil;

  /// The day of a single ticket.
  final DateTime? validOn;

  /// The uses of a clipping card, and how long one lasts.
  final int? uses;
  final int? useMinutes;

  /// The uses made of a clipping card; the trips of any other ticket.
  final int used;
  final bool autoRenew;

  /// How much of its period or of its uses is spent, in percent; null when
  /// that has no meaning (no period, not valid now).
  final int? elapsed;
  final String? operator;

  /// The other operators it is valid with.
  final List<String> secondaryOperators;

  /// The brand it belongs to (Interrail, Deutschlandticket…).
  final String? product;

  /// Path of its logo, under the server's static folder.
  final String? logo;
  final List<String> countryCodes;
  final String? notes;

  /// In metres, within [countryCodes] when it has some.
  final double length;

  /// Per trip, or per use of a clipping card, in the user's currency.
  final double? pricePerTrip;
  final int tripCount;

  TicketKind get kind {
    if (uses != null) return TicketKind.clippingCard;
    if (validFrom != null || validUntil != null) return TicketKind.pass;
    return TicketKind.single;
  }

  /// It can still be used, now or later.
  bool get isCurrent => switch (state) {
    TicketState.valid || TicketState.active || TicketState.upcoming => true,
    _ => false,
  };

  /// Whether a trip on [day] can be made with it.
  bool covers(DateTime day) {
    final uses = this.uses;
    // Several trips may share one timed use.
    if (uses != null && useMinutes == null && used >= uses) return false;
    final date = DateTime(day.year, day.month, day.day);
    final on = validOn, from = validFrom, until = validUntil;
    if (on != null) return on == date;
    if (from == null && until == null) return isCurrent;
    return (from == null || !date.isBefore(from)) &&
        (until == null || !date.isAfter(until));
  }

  /// Only a ticket without dates is switched on and off by hand.
  bool get hasManualSwitch =>
      validFrom == null &&
      validUntil == null &&
      validOn == null &&
      state != TicketState.used;
}

/// A ticket and its renewals.
class TicketGroup {
  const TicketGroup({
    required this.name,
    required this.ticketIds,
    required this.isLive,
    required this.spent,
    required this.trips,
    required this.length,
    required this.pricePerTrip,
    required this.pricePerKm,
    required this.operators,
    required this.secondaryOperators,
    required this.countryCodes,
    required this.mixedFields,
    required this.hasMixedNames,
  });

  factory TicketGroup.fromJson(Map<String, dynamic> json) => TicketGroup(
    name: json['name'] as String,
    ticketIds: [for (final id in json['ticket_ids'] as List) jsonInt(id)!],
    isLive: json['live'] == true,
    spent: jsonDouble(json['spent']) ?? 0,
    trips: jsonInt(json['trips']) ?? 0,
    length: (jsonDouble(json['km']) ?? 0) * 1000,
    pricePerTrip: jsonDouble(json['per_trip']),
    pricePerKm: jsonDouble(json['per_km']),
    operators: [for (final o in json['operators'] as List) o as String],
    secondaryOperators: [
      for (final o in json['secondary_operators'] as List) o as String,
    ],
    countryCodes: _names(json['countries']),
    mixedFields: {for (final f in json['mixed'] as List) f as String},
    hasMixedNames: json['mixed_names'] == true,
  );

  final String name;

  /// The newest first.
  final List<int> ticketIds;

  /// One of its tickets can still be used.
  final bool isLive;

  /// Money in the user's currency, [length] in metres.
  final double spent;
  final int trips;
  final double length;
  final double? pricePerTrip;
  final double? pricePerKm;
  final List<String> operators;
  final List<String> secondaryOperators;
  final List<String> countryCodes;

  /// The columns its tickets differ in, left empty when editing them all.
  final Set<String> mixedFields;
  final bool hasMixedNames;
}

/// A trip's part of the price of one of its tickets, in that ticket's
/// currency.
class TicketShare {
  const TicketShare({required this.ticketId, required this.amount});

  final int ticketId;
  final double amount;
}

/// All that `ticket_list?fromApp=true` says.
class TicketList {
  const TicketList({
    this.tickets = const [],
    this.groups = const [],
    this.shares = const {},
    this.userCurrency,
    this.minRenewDays = 28,
  });

  factory TicketList.fromJson(Map<String, dynamic> json) => TicketList(
    tickets: [
      for (final t in json['tickets'] as List)
        Ticket.fromJson(t as Map<String, dynamic>),
    ],
    groups: [
      for (final g in json['groups'] as List)
        TicketGroup.fromJson(g as Map<String, dynamic>),
    ],
    shares: {
      for (final e in (json['trips'] as Map<String, dynamic>).entries)
        int.parse(e.key): [
          for (final s in e.value as List)
            TicketShare(
              ticketId: jsonInt((s as Map)['ticket_id'])!,
              amount: jsonDouble(s['share']) ?? 0,
            ),
        ],
    },
    userCurrency: jsonText(json['user_currency']),
    minRenewDays: jsonInt(json['min_renew_days']) ?? 28,
  );

  /// The newest first.
  final List<Ticket> tickets;
  final List<TicketGroup> groups;

  /// The tickets of each trip, the main one first.
  final Map<int, List<TicketShare>> shares;
  final String? userCurrency;

  /// The shortest pass that can renew itself.
  final int minRenewDays;

  Ticket? byId(int uid) => tickets.where((t) => t.uid == uid).firstOrNull;

  /// The tickets of a trip, the main one first.
  List<Ticket> ofTrip(int tripId) => [
    for (final share in shares[tripId] ?? const <TicketShare>[])
      ?byId(share.ticketId),
  ];

  /// The one ticket that covers [day] and is valid with one of [operators];
  /// null when there are several, as there is then no telling which.
  Ticket? suggestedFor(DateTime? day, List<String> operators) {
    if (day == null || operators.isEmpty) return null;
    final wanted = {for (final o in operators) o.toLowerCase()};
    final fitting = [
      for (final t in tickets)
        if (t.covers(day) &&
            [
              ?t.operator,
              ...t.secondaryOperators,
            ].any((o) => wanted.contains(o.toLowerCase())))
          t,
    ];
    return fitting.length == 1 ? fitting.single : null;
  }

  /// The ticket that stands for [group]: the newest one that can be used, or
  /// else the newest.
  Ticket? latestOf(TicketGroup group) {
    final tickets = [for (final id in group.ticketIds) ?byId(id)];
    // A renewal bought ahead does not hide the ticket in use.
    for (final wanted in const [
      {TicketState.valid, TicketState.active},
      {TicketState.upcoming},
    ]) {
      for (final t in tickets) {
        if (wanted.contains(t.state)) return t;
      }
    }
    return tickets.firstOrNull;
  }
}

List<String> _names(Object? text) => [
  for (final name in (jsonText(text) ?? '').split(','))
    if (name.trim().isNotEmpty) name.trim(),
];
