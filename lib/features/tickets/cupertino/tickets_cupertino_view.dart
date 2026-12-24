import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/features/tickets/ticket_actions.dart';
import 'package:trainlog_app/features/tickets/ticket_form.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/features/tickets/ticket_page.dart';
import 'package:trainlog_app/features/tickets/tickets_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/ticket_logo.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';

/// The tickets on iOS: an inset grouped list for the current ones and one
/// for the past ones, a row per ticket and its renewals. Swipe left or long
/// press to renew, edit or delete.
class TicketsCupertinoView extends StatelessWidget {
  const TicketsCupertinoView({super.key});

  Future<void> _delete(BuildContext context, Ticket ticket) async {
    final page = context.read<TicketsPageController>();
    if (!await confirmDeleteTicket(context, ticket)) return;
    final done = await page.delete(ticket);
    if (!done && context.mounted) showUserListFailure(context, page);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final page = context.watch<TicketsPageController>();

    if (page.needsWebPage) {
      return GlassBarePage(
        title: loc.menuTicketsTitle,
        subtitle: loc.userListOldServer,
        slivers: const [
          SliverFillRemaining(
            child: TrainlogWebPage(trainlogPage: 'ticket_list'),
          ),
        ],
      );
    }

    return GlassBarePage(
      title: loc.menuTicketsTitle,
      subtitle: page.error != null && !page.isEmpty
          ? loc.userListShowingSaved
          : null,
      trailing: GlassIconButton(
        icon: AdaptiveIcons.add,
        tooltip: loc.addTicketPageTitle,
        onPressed: () => showTicketForm(context),
      ),
      onRefresh: page.refresh,
      slivers: [
        if (page.isLoading)
          const GlassPageMessage(null)
        else if (page.isEmpty)
          GlassPageMessage(
            page.error == null ? loc.ticketsEmpty : loc.userListLoadFailed,
          )
        else ...[
          _section(context, page, loc.ticketsCurrentTitle, page.currentGroups),
          _section(context, page, loc.ticketsPastTitle, page.pastGroups),
        ],
      ],
    );
  }

  Widget _section(
    BuildContext context,
    TicketsPageController page,
    String title,
    List<TicketGroup> groups,
  ) {
    if (groups.isEmpty) return const SliverToBoxAdapter();
    return GlassPageSection(
      title: title,
      child: SwipeActionsScope(
        child: AppGroupedSection(
          dividerIndent: 68,
          children: [
            for (final group in groups)
              if (page.latestOf(group) case final ticket?)
                _tile(context, page, group, ticket),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    TicketsPageController page,
    TicketGroup group,
    Ticket ticket,
  ) {
    final loc = AppLocalizations.of(context)!;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    void renew() =>
        showTicketForm(context, mode: TicketFormMode.renew, ticket: ticket);
    void edit() =>
        showTicketForm(context, mode: TicketFormMode.edit, ticket: ticket);
    void delete() => _delete(context, ticket);
    return AppListTile(
      key: ValueKey('ticket-${ticket.uid}'),
      leading: TicketLogo(ticket: ticket),
      title: Text(group.name),
      subtitle: Text(ticket.summary(context)),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(formatMoney(context, group.spent, page.userCurrency)),
          Text(
            loc.addTripOperatorTripCount(group.trips),
            style: CupertinoTheme.of(context).textTheme.tabLabelTextStyle
                .copyWith(color: secondary, letterSpacing: 0),
          ),
        ],
      ),
      onTap: () => TicketPage.open(context, ticket.uid),
      swipeActions: [
        SwipeAction(
          icon: AdaptiveIcons.delete,
          label: loc.deleteButton,
          isDestructive: true,
          onPressed: delete,
        ),
        SwipeAction(
          icon: AdaptiveIcons.edit,
          label: loc.tripsDetailsEditButton,
          onPressed: edit,
        ),
        SwipeAction(
          icon: AdaptiveIcons.refresh,
          label: loc.ticketRenew,
          color: CupertinoTheme.of(context).primaryColor,
          onPressed: renew,
        ),
      ],
      contextMenuActions: [
        AppContextMenuAction(
          icon: AdaptiveIcons.refresh,
          label: loc.ticketRenew,
          onPressed: renew,
        ),
        AppContextMenuAction(
          icon: AdaptiveIcons.edit,
          label: loc.tripsDetailsEditButton,
          onPressed: edit,
        ),
        AppContextMenuAction(
          icon: AdaptiveIcons.delete,
          label: loc.deleteButton,
          isDestructive: true,
          onPressed: delete,
        ),
      ],
    );
  }
}
