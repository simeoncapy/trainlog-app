import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';

/// The list of tags: invitations to answer, then the tags.
class TagsPageController extends UserListController {
  TagsPageController(this._tags) : super(_tags);

  final TagsProvider _tags;

  List<Tag> get tags => _tags.list.tags;
  List<TagInvitation> get invitations => _tags.list.invitations;

  /// Nothing to show yet, not even an empty list.
  bool get isLoading => !_tags.hasData && _tags.error == null;
  bool get isEmpty => tags.isEmpty && invitations.isEmpty;
  UserListError? get error => _tags.error;

  /// The server cannot give the list to the app: show its web page.
  bool get needsWebPage => error == UserListError.serverTooOld;

  Future<void> refresh() => _tags.refresh();

  Future<bool> respond(TagInvitation invitation, {required bool accept}) =>
      run(() => _tags.respond(invitation.tagId, accept: accept));

  /// Deletes the user's own tag, or leaves one shared with them.
  Future<bool> remove(Tag tag) =>
      run(() => tag.isOwner ? _tags.delete(tag.uid) : _tags.leave(tag.uid));
}
