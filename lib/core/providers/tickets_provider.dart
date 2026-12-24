import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';
import 'package:trainlog_app/core/services/api/tickets_api.dart';

/// The user's tickets, their groups, and each trip's share of them.
class TicketsProvider extends UserListProvider<TicketList, TicketsApi> {
  TicketsProvider({super.store});

  @override
  String get storeName => 'tickets';

  @override
  TicketList get emptyList => const TicketList();

  @override
  TicketList parse(Map<String, dynamic> json) => TicketList.fromJson(json);

  @override
  Future<Map<String, dynamic>> fetch(TicketsApi api, String username) =>
      api.fetch(username);

  /// Creates or edits a ticket and returns its id.
  Future<int> save(TicketDraft draft) =>
      change((api, user) => api.save(user, draft));

  Future<void> saveGroup(int ticketId, TicketGroupDraft draft) =>
      change((api, user) => api.saveGroup(user, ticketId, draft));

  Future<void> delete(int ticketId) =>
      change((api, user) => api.delete(user, ticketId));

  Future<void> toggleActive(int ticketId) =>
      change((api, user) => api.toggleActive(user, ticketId));

  /// The brands to offer in the form: those the server knows and those of the
  /// user's tickets, or only the latter without a connection.
  Future<List<String>> brands() async {
    final own = {for (final t in list.tickets) ?t.product};
    final known = await read((api, user) => api.fetchBrands(user));
    return {...own, ...?known}.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }
}
