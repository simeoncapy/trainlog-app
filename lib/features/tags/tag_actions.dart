import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';

// Questions asked by both designs before a change to a tag.

/// Asks before deleting the user's own tag, or leaving one shared with them.
Future<bool> confirmRemoveTag(BuildContext context, Tag tag) {
  final loc = AppLocalizations.of(context)!;
  if (tag.isOwner) {
    return AdaptiveDialog.confirmDelete(
      context: context,
      title: loc.tagDeleteTitle(tag.name),
      message: loc.tagDeleteMessage(tag.tripCount),
      confirmLabel: loc.deleteButton,
    );
  }
  return AdaptiveDialog.confirm(
    context: context,
    title: tag.name,
    message: loc.tagLeaveMessage,
    confirmLabel: loc.tagLeave,
    destructive: true,
  );
}

Future<bool> confirmRemoveMember(BuildContext context, TagMember member) {
  final loc = AppLocalizations.of(context)!;
  return AdaptiveDialog.confirm(
    context: context,
    title: member.username,
    message: loc.tagRemoveMemberMessage(member.username),
    confirmLabel: loc.tagRemoveMember,
    destructive: true,
  );
}
