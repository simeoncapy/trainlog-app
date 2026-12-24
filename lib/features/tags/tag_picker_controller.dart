import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';

/// The tags of a trip being chosen, and a new one made of the text searched.
class TagPickerController extends UserListController {
  TagPickerController(this._tags, {required List<int> selected})
    : _selected = [...selected],
      super(_tags);

  final TagsProvider _tags;
  final List<int> _selected;
  String _query = '';

  List<int> get selected => List.unmodifiable(_selected);
  bool isSelected(Tag tag) => _selected.contains(tag.uid);

  String get query => _query.trim();
  set query(String value) {
    _query = value;
    notify();
  }

  List<Tag> get tags {
    final wanted = query.toLowerCase();
    return [
      for (final tag in _tags.list.tags)
        if (tag.name.toLowerCase().contains(wanted)) tag,
    ];
  }

  /// The text searched is not the name of a tag yet.
  bool get canCreate =>
      !isBusy &&
      query.isNotEmpty &&
      !_tags.list.tags.any((t) => t.name.toLowerCase() == query.toLowerCase());

  void toggle(Tag tag) {
    if (!_selected.remove(tag.uid)) _selected.add(tag.uid);
    notify();
  }

  /// Creates a tag named after the text searched, and selects it.
  Future<bool> create() => run(() async {
    final id = await _tags.create(
      name: query,
      colour: _tags.list.suggestedColour ?? tagColours.first,
      type: TagType.voyage,
    );
    _selected.add(id);
  });
}
