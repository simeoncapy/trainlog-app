import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';

/// The tags of a saved trip, changed without opening its editor.
class TripTagsController extends UserListController {
  TripTagsController(this._tags, this.tripId) : super(_tags);

  final TagsProvider _tags;
  final int tripId;

  bool get isAvailable => _tags.hasData;
  List<Tag> get tags => _tags.list.ofTrip(tripId);

  Future<bool> setTags(List<int> ids) =>
      run(() => _tags.setTripTags(tripId, ids.toSet()));
}
