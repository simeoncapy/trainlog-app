import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/friend.dart';
import 'package:trainlog_app/features/friends/friend_actions.dart';
import 'package:trainlog_app/features/friends/friend_details.dart';
import 'package:trainlog_app/features/friends/friend_profile_page.dart';
import 'package:trainlog_app/features/friends/friends_page.dart';
import 'package:trainlog_app/features/friends/friends_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_app_bar.dart';
import 'package:trainlog_app/widgets/dismissible_error_banner_block.dart';
import 'package:trainlog_app/widgets/error_banner.dart';
import 'package:trainlog_app/widgets/monogram.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/user_lists/material/form_save_page.dart';
import 'package:trainlog_app/widgets/user_lists/material/tile_card.dart';

/// The friends on Android: the requests to answer, a card per friend, then
/// the requests sent. The shell draws the app bar and the FAB.
class FriendsMaterialView extends StatefulWidget {
  const FriendsMaterialView({super.key, required this.onPrimaryActionsReady});

  final SetPrimaryActions onPrimaryActionsReady;

  @override
  State<FriendsMaterialView> createState() => _FriendsMaterialViewState();
}

class _FriendsMaterialViewState extends State<FriendsMaterialView> {
  bool? _hasAction;

  /// The FAB, but not over the web page, which has its own search.
  void _updateAction(bool shown) {
    if (_hasAction == shown) return;
    _hasAction = shown;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onPrimaryActionsReady([
        if (shown)
          AppPrimaryAction(
            icon: Icons.person_add_alt_1,
            tooltip: AppLocalizations.of(context)!.tagAddFriends,
            onPressed: () =>
                addFriend(context, context.read<FriendsPageController>()),
          ),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final page = context.watch<FriendsPageController>();
    _updateAction(!page.needsWebPage);

    if (page.needsWebPage) {
      return Column(
        children: [
          DismissibleErrorBannerBlock(
            message: loc.userListOldServer,
            severity: ErrorSeverity.info,
          ),
          const Expanded(child: TrainlogWebPage(trainlogPage: 'friends')),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: page.refresh,
      child: page.isLoading
          ? const PageMessage(null)
          : page.isEmpty
          ? PageMessage(
              page.error == null ? loc.friendsEmpty : loc.userListLoadFailed,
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
                ..._section(loc.friendsIncomingTitle, [
                  for (final request in page.incoming)
                    _incoming(loc, page, request),
                ]),
                ..._section(loc.menuFriendsTitle, [
                  for (final friend in page.friends) _friend(loc, page, friend),
                ]),
                ..._section(loc.friendsOutgoingTitle, [
                  for (final request in page.outgoing)
                    _outgoing(loc, page, request),
                ]),
              ],
            ),
    );
  }

  List<Widget> _section(String title, List<Widget> tiles) => [
    if (tiles.isNotEmpty) ...[
      TripFormSectionLabel(title),
      const SizedBox(height: 8),
      for (final tile in tiles)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TileCard(children: [tile]),
        ),
      const SizedBox(height: 16),
    ],
  ];

  Widget? _requestDate(Friend request) {
    final text = friendRequestText(context, request);
    return text == null ? null : Text(text);
  }

  Widget _incoming(
    AppLocalizations loc,
    FriendsPageController page,
    Friend request,
  ) => Column(
    key: ValueKey('incoming-${request.uid}'),
    children: [
      ListTile(
        leading: Monogram(username: request.username, highlight: false),
        title: Text(request.username),
        subtitle: _requestDate(request),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: page.isBusy
                  ? null
                  : () => runFriendChange(
                      context,
                      page,
                      () => page.dropRequest(request),
                    ),
              child: Text(loc.tagInviteDecline),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: page.isBusy
                  ? null
                  : () => runFriendChange(
                      context,
                      page,
                      () => page.accept(request),
                    ),
              child: Text(loc.tagInviteAccept),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _friend(
    AppLocalizations loc,
    FriendsPageController page,
    Friend friend,
  ) => ListTile(
    key: ValueKey('friend-${friend.uid}'),
    leading: Monogram(username: friend.username, highlight: false),
    title: Text(friend.username),
    subtitle: FriendDetails(friend),
    onTap: () => FriendProfilePage.open(context, friend.username),
    trailing: PopupMenuButton<VoidCallback>(
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: () => removeFriend(context, page, friend),
          child: Text(loc.tagRemoveMember),
        ),
      ],
    ),
  );

  Widget _outgoing(
    AppLocalizations loc,
    FriendsPageController page,
    Friend request,
  ) => ListTile(
    key: ValueKey('outgoing-${request.uid}'),
    leading: Monogram(username: request.username, highlight: false),
    title: Text(request.username),
    subtitle: _requestDate(request),
    trailing: TextButton(
      onPressed: page.isBusy
          ? null
          : () =>
                runFriendChange(context, page, () => page.dropRequest(request)),
      child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
    ),
  );
}

/// The friends opened over another page (a tag's), with the app bar and the
/// FAB the shell gives them in the menu.
class FriendsMaterialPage extends StatefulWidget {
  const FriendsMaterialPage({super.key});

  @override
  State<FriendsMaterialPage> createState() => _FriendsMaterialPageState();
}

class _FriendsMaterialPageState extends State<FriendsMaterialPage> {
  List<AppPrimaryAction> _actions = const [];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AdaptiveAppBar(
      title: AppLocalizations.of(context)!.menuFriendsTitle,
      onBack: () => Navigator.of(context).pop(),
    ),
    floatingActionButton: _actions.isEmpty
        ? null
        : FloatingActionButton(
            // The shell's own FAB may be on the page below.
            heroTag: 'friends-add',
            tooltip: _actions.first.tooltip,
            onPressed: _actions.first.onPressed,
            child: Icon(_actions.first.icon),
          ),
    body: SafeArea(
      top: false,
      child: FriendsPage(
        onPrimaryActionsReady: (actions) => setState(() => _actions = actions),
      ),
    ),
  );
}
