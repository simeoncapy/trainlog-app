import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';

/// One ticket with its renewals, and their trips.
class TicketPageController extends UserListController {
  TicketPageController(
    this._tickets,
    int ticketId, {
    required Future<List<Trips>> Function(Set<int> ids) loadTrips,
  }) : _ticketId = ticketId,
       _loadTrips = loadTrips,
       super(_tickets) {
    _refreshTrips();
  }

  final TicketsProvider _tickets;
  int _ticketId;
  final Future<List<Trips>> Function(Set<int> ids) _loadTrips;
  Set<int>? _tripIds;
  List<Trips> _trips = const [];

  /// Null once its last ticket is gone.
  TicketGroup? get group => _tickets.list.groups
      .where((g) => g.ticketIds.contains(_ticketId))
      .firstOrNull;

  /// The ticket in use, or else the newest.
  Ticket? get latest => switch (group) {
    final group? => _tickets.list.latestOf(group),
    null => null,
  };

  /// The newest first.
  List<Ticket> get tickets => [
    for (final id in group?.ticketIds ?? const <int>[])
      ?_tickets.list.byId(id),
  ];

  String? get userCurrency => _tickets.list.userCurrency;

  List<Trips> get trips => _trips;

  /// What [trip] cost of the group's tickets, with their currency.
  ({double amount, String currency})? shareOf(Trips trip) {
    final ids = {...?group?.ticketIds};
    double? amount;
    String? currency;
    for (final s in _tickets.list.shares[int.parse(trip.uid)] ?? const []) {
      if (!ids.contains(s.ticketId)) continue;
      final ticket = _tickets.list.byId(s.ticketId);
      // Two tickets of one group on a trip, in two currencies: no sum.
      if (ticket == null || (currency ?? ticket.currency) != ticket.currency) {
        continue;
      }
      currency = ticket.currency;
      amount = (amount ?? 0) + s.amount;
    }
    return amount == null || currency == null
        ? null
        : (amount: amount, currency: currency);
  }

  Future<bool> delete(Ticket ticket) => run(() async {
    // The page stays on the group while it has another ticket.
    if (ticket.uid == _ticketId) {
      _ticketId =
          tickets.where((t) => t.uid != ticket.uid).firstOrNull?.uid ??
          _ticketId;
    }
    await _tickets.delete(ticket.uid);
  });

  Future<bool> toggleActive(Ticket ticket) =>
      run(() => _tickets.toggleActive(ticket.uid));

  @override
  void sourceChanged() {
    super.sourceChanged();
    _refreshTrips();
  }

  /// Read again at each change: a trip may have been edited meanwhile.
  Future<void> _refreshTrips() async {
    final ticketIds = {...?group?.ticketIds};
    final ids = {
      for (final e in _tickets.list.shares.entries)
        if (e.value.any((s) => ticketIds.contains(s.ticketId))) e.key,
    };
    _tripIds = ids;
    final trips = await _loadTrips(ids);
    if (isDisposed || !identical(ids, _tripIds)) return;
    _trips = trips;
    notify();
  }
}
