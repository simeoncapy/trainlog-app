import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';

/// The list of tickets: a row per ticket and its renewals, those that can
/// still be used first.
class TicketsPageController extends UserListController {
  TicketsPageController(this._tickets) : super(_tickets);

  final TicketsProvider _tickets;

  List<TicketGroup> get currentGroups => [
    for (final g in _tickets.list.groups)
      if (g.isLive) g,
  ];
  List<TicketGroup> get pastGroups => [
    for (final g in _tickets.list.groups)
      if (!g.isLive) g,
  ];

  Ticket? latestOf(TicketGroup group) => _tickets.list.latestOf(group);

  String? get userCurrency => _tickets.list.userCurrency;

  /// Nothing to show yet, not even an empty list.
  bool get isLoading => !_tickets.hasData && _tickets.error == null;
  bool get isEmpty => _tickets.list.groups.isEmpty;
  UserListError? get error => _tickets.error;

  /// The server cannot give the list to the app: show its web page.
  bool get needsWebPage => error == UserListError.serverTooOld;

  Future<void> refresh() => _tickets.refresh();

  Future<bool> delete(Ticket ticket) => run(() => _tickets.delete(ticket.uid));
}
