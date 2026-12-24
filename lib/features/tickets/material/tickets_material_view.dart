import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/features/tickets/ticket_actions.dart';
import 'package:trainlog_app/features/tickets/ticket_form.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/features/tickets/ticket_page.dart';
import 'package:trainlog_app/features/tickets/tickets_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/dismissible_error_banner_block.dart';
import 'package:trainlog_app/widgets/error_banner.dart';
import 'package:trainlog_app/widgets/ticket_logo.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/user_lists/material/form_save_page.dart';
import 'package:trainlog_app/widgets/user_lists/material/tile_card.dart';

/// The tickets on Android: a card per ticket and its renewals, the current
/// ones first, with an overflow menu. The shell draws the app bar and the FAB.
class TicketsMaterialView extends StatefulWidget {
  const TicketsMaterialView({super.key, required this.onPrimaryActionsReady});

  final SetPrimaryActions onPrimaryActionsReady;

  @override
  State<TicketsMaterialView> createState() => _TicketsMaterialViewState();
}

class _TicketsMaterialViewState extends State<TicketsMaterialView> {
  bool? _hasAction;

  /// The FAB, but not over the web page, which has its own button.
  void _updateAction(bool shown) {
    if (_hasAction == shown) return;
    _hasAction = shown;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onPrimaryActionsReady([
        if (shown)
          AppPrimaryAction(
            icon: AdaptiveIcons.add,
            tooltip: AppLocalizations.of(context)!.addTicketPageTitle,
            onPressed: () => showTicketForm(context),
          ),
      ]);
    });
  }

  Future<void> _delete(Ticket ticket) async {
    final page = context.read<TicketsPageController>();
    if (!await confirmDeleteTicket(context, ticket)) return;
    final done = await page.delete(ticket);
    if (!done && mounted) showUserListFailure(context, page);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final page = context.watch<TicketsPageController>();
    _updateAction(!page.needsWebPage);

    if (page.needsWebPage) {
      return Column(
        children: [
          DismissibleErrorBannerBlock(
            message: loc.userListOldServer,
            severity: ErrorSeverity.info,
          ),
          const Expanded(child: TrainlogWebPage(trainlogPage: 'ticket_list')),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: page.refresh,
      child: page.isLoading
          ? const PageMessage(null)
          : page.isEmpty
          ? PageMessage(
              page.error == null ? loc.ticketsEmpty : loc.userListLoadFailed,
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              // Room for the FAB under the last card.
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                if (page.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ErrorBanner(
                      message: loc.userListShowingSaved,
                      severity: ErrorSeverity.info,
                    ),
                  ),
                ..._section(page, loc.ticketsCurrentTitle, page.currentGroups),
                ..._section(page, loc.ticketsPastTitle, page.pastGroups),
              ],
            ),
    );
  }

  List<Widget> _section(
    TicketsPageController page,
    String title,
    List<TicketGroup> groups,
  ) => [
    if (groups.isNotEmpty) ...[
      TripFormSectionLabel(title),
      const SizedBox(height: 8),
      for (final group in groups)
        if (page.latestOf(group) case final ticket?) _card(page, group, ticket),
      const SizedBox(height: 16),
    ],
  ];

  Widget _card(TicketsPageController page, TicketGroup group, Ticket ticket) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      key: ValueKey('ticket-${ticket.uid}'),
      padding: const EdgeInsets.only(bottom: 8),
      child: TileCard(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.only(left: 16),
            leading: TicketLogo(ticket: ticket),
            title: Text(group.name),
            subtitle: Text(
              '${ticket.summary(context)}\n'
              '${formatMoney(context, group.spent, page.userCurrency)} · '
              '${loc.addTripOperatorTripCount(group.trips)}',
            ),
            isThreeLine: true,
            titleTextStyle: theme.textTheme.titleMedium,
            onTap: () => TicketPage.open(context, ticket.uid),
            trailing: PopupMenuButton<VoidCallback>(
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: () => showTicketForm(
                    context,
                    mode: TicketFormMode.renew,
                    ticket: ticket,
                  ),
                  child: Text(loc.ticketRenew),
                ),
                PopupMenuItem(
                  value: () => showTicketForm(
                    context,
                    mode: TicketFormMode.edit,
                    ticket: ticket,
                  ),
                  child: Text(loc.tripsDetailsEditButton),
                ),
                PopupMenuItem(
                  value: () => _delete(ticket),
                  child: Text(loc.deleteButton),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
