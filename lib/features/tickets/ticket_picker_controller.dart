import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';
import 'package:trainlog_app/utils/search_text.dart';

/// The tickets of a trip being chosen; the first one chosen is the main one.
class TicketPickerController extends UserListController {
  TicketPickerController(this._tickets, {required List<int> selected, this.day})
    : _selected = [...selected],
      super(_tickets);

  final TicketsProvider _tickets;

  /// The day of the trip, when it is known.
  final DateTime? day;
  final List<int> _selected;
  String _query = '';
  bool _showsPast = false;

  List<int> get selected => List.unmodifiable(_selected);
  bool isSelected(Ticket ticket) => _selected.contains(ticket.uid);

  /// Whatever the case and the accents, as the trips search.
  set query(String value) {
    _query = searchText(value);
    notify();
  }

  /// Those a trip on [day] can be made with.
  List<Ticket> get ofTheDay => _matching(_coversDay);

  List<Ticket> get current => _matching((t) => t.isCurrent && !_coversDay(t));

  /// The past ones: when asked for, searched, or already on the trip.
  List<Ticket> get others => _matching(
    (t) => _isPast(t) && (_showsPast || _query.isNotEmpty || isSelected(t)),
  );

  /// There are past tickets that are not shown.
  bool get canShowPast =>
      !_showsPast &&
      _query.isEmpty &&
      _tickets.list.tickets.any((t) => _isPast(t) && !isSelected(t));

  void showPast() {
    _showsPast = true;
    notify();
  }

  void toggle(Ticket ticket) {
    if (!_selected.remove(ticket.uid)) _selected.add(ticket.uid);
    notify();
  }

  /// Selects a ticket just created.
  void add(int ticketId) {
    if (_selected.contains(ticketId)) return;
    _selected.add(ticketId);
    notify();
  }

  bool _coversDay(Ticket t) => day != null && t.covers(day!);
  bool _isPast(Ticket t) => !t.isCurrent && !_coversDay(t);

  List<Ticket> _matching(bool Function(Ticket) test) => [
    for (final t in _tickets.list.tickets)
      if (test(t) &&
          [
            t.name,
            t.operator,
            t.product,
          ].any((text) => text != null && searchText(text).contains(_query)))
        t,
  ];
}
