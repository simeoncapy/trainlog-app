import 'package:trainlog_app/core/services/api/user_list_api.dart';
import 'package:trainlog_app/utils/json_utils.dart';

/// What the ticket form holds. The kind of the ticket follows from the fields
/// given (see `Ticket.kind`).
class TicketDraft {
  const TicketDraft({
    this.uid,
    required this.name,
    required this.price,
    required this.currency,
    required this.purchasingDate,
    this.validFrom,
    this.validUntil,
    this.validOn,
    this.uses,
    this.useMinutes,
    this.autoRenew = false,
    this.product,
    this.operator,
    this.secondaryOperators = const [],
    this.countryCodes = const [],
    this.notes,
  });

  /// The ticket edited; null for a new one.
  final int? uid;
  final String name;
  final double price;
  final String currency;
  final DateTime purchasingDate;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final DateTime? validOn;
  final int? uses;
  final int? useMinutes;
  final bool autoRenew;

  /// The brand. Null leaves it to the name, unless the name speaks of one: the
  /// server then takes it that the user removed it.
  final String? product;
  final String? operator;
  final List<String> secondaryOperators;
  final List<String> countryCodes;
  final String? notes;

  Map<String, dynamic> toForm() => formFields({
    'ticket_id': uid,
    'name': name,
    'price': price,
    'currency': currency,
    'purchasing_date': formDate(purchasingDate),
    'valid_from': formDate(validFrom),
    'valid_until': formDate(validUntil),
    'valid_on': formDate(validOn),
    'uses': uses,
    'use_minutes': useMinutes,
    'auto_renew': autoRenew ? '1' : null,
    'product': product,
    'operator': operator,
    'secondary_operators': secondaryOperators.isEmpty
        ? null
        : secondaryOperators.join(', '),
    'active_countries[]': countryCodes.isEmpty ? null : countryCodes,
    'notes': notes,
  });
}

class TicketsApi extends UserListApi {
  TicketsApi(super.client);

  Future<Map<String, dynamic>> fetch(String username) =>
      readPage('/u/$username/ticket_list');

  /// Creates or edits a ticket and returns its id.
  Future<int> save(String username, TicketDraft draft) async {
    final answer = await act('/u/$username/save_ticket', draft.toForm());
    return jsonInt(answer['uid'])!;
  }

  /// The ticket's trips are kept, without it.
  Future<void> delete(String username, int ticketId) =>
      act('/u/$username/delete_ticket/$ticketId');

  Future<void> toggleActive(String username, int ticketId) =>
      act('/u/$username/toggle_ticket_active/$ticketId');
}
