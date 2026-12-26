import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:trainlog_app/features/friends/friends_page.dart';
import 'package:trainlog_app/features/tags/tag_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';

/// Picks friends to invite to the tag of [page], and invites them.
Future<void> showInviteFriendsSheet(
  BuildContext context,
  TagPageController page,
) async {
  final loc = AppLocalizations.of(context)!;
  final friends = page.invitableFriends;
  if (!page.hasFriends) {
    final add = await AdaptiveDialog.confirm(
      context: context,
      title: loc.tagInviteFriends,
      message: loc.tagNoFriendsYet,
      confirmLabel: loc.tagAddFriends,
    );
    if (!add || !context.mounted) return;
    await FriendsPage.open(context);
    // A friend may have accepted meanwhile.
    return page.refresh();
  }
  if (friends.isEmpty) {
    AdaptiveInformationMessage.showInfo(loc.tagNoFriendsToInvite);
    return;
  }
  final picked = await showAdaptiveContentSheet<List<String>>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (_) => _InviteFriends(friends: friends),
  );
  if (picked == null || picked.isEmpty) return;
  final done = await page.invite(picked);
  if (!context.mounted) return;
  if (done && page.invitedAlready) {
    AdaptiveInformationMessage.showInfo(loc.tagInviteExists);
  } else if (done) {
    AdaptiveInformationMessage.showInfoWithIcon(
      context,
      loc.tagInviteSent,
      kind: AdaptiveMessageKind.success,
    );
  } else {
    showUserListFailure(context, page);
  }
}

class _InviteFriends extends StatefulWidget {
  const _InviteFriends({required this.friends});

  final List<String> friends;

  @override
  State<_InviteFriends> createState() => _InviteFriendsState();
}

class _InviteFriendsState extends State<_InviteFriends> {
  final Set<String> _picked = {};

  void _toggle(String friend) => setState(
    () =>
        _picked.contains(friend) ? _picked.remove(friend) : _picked.add(friend),
  );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onInvite = _picked.isEmpty
        ? null
        : () => Navigator.of(context).pop(_picked.toList());
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              loc.tagInviteFriends,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: PlatformView(
                  material: (_) => Column(
                    children: [
                      for (final friend in widget.friends)
                        CheckboxListTile(
                          title: Text(friend),
                          value: _picked.contains(friend),
                          onChanged: (_) => _toggle(friend),
                        ),
                    ],
                  ),
                  cupertino: (_) => AppGroupedSection(
                    children: [
                      for (final friend in widget.friends)
                        AppListTile.form(
                          title: friend,
                          onTap: () => _toggle(friend),
                          trailing: Icon(
                            _picked.contains(friend)
                                ? CupertinoIcons.checkmark_circle_fill
                                : CupertinoIcons.circle,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            PlatformView(
              material: (_) => FilledButton(
                onPressed: onInvite,
                child: Text(loc.tagInviteFriends),
              ),
              cupertino: (_) => GlassPrimaryButton(
                label: loc.tagInviteFriends,
                icon: CupertinoIcons.person_add,
                onPressed: onInvite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
