import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';

/// The form of a new tag, or of [edited].
class TagFormController extends UserListController {
  TagFormController(this._tags, {this.edited, String name = ''})
    : _name = edited?.name ?? name,
      _colour =
          edited?.colour ?? _tags.list.suggestedColour ?? colours.first,
      _type = edited?.type ?? TagType.voyage,
      super(_tags);

  /// The ready-made colours, as the server takes them.
  static const colours = [
    '#e53935',
    '#fb8c00',
    '#fdd835',
    '#7cb342',
    '#2e7d32',
    '#00897b',
    '#00acc1',
    '#1e88e5',
    '#3949ab',
    '#8e24aa',
    '#d81b60',
    '#6d4c41',
  ];

  final TagsProvider _tags;
  final Tag? edited;
  String _name;
  String _colour;
  TagType _type;

  String get name => _name;
  set name(String value) {
    _name = value;
    notify();
  }

  /// `#rrggbb`.
  String get colour => _colour;
  set colour(String value) {
    _colour = value;
    notify();
  }

  bool get hasCustomColour => !colours.contains(_colour.toLowerCase());

  TagType get type => _type;
  set type(TagType value) {
    _type = value;
    notify();
  }

  bool get canSave => !isBusy && _name.trim().isNotEmpty;

  /// The tag saved, once [save] succeeded.
  int? get savedId => _savedId;
  int? _savedId;

  Future<bool> save() => run(() async {
    final name = _name.trim();
    final edited = this.edited;
    if (edited == null) {
      _savedId = await _tags.create(name: name, colour: _colour, type: _type);
    } else {
      await _tags.update(
        edited.uid,
        name: name,
        colour: _colour,
        type: _type,
      );
      _savedId = edited.uid;
    }
  });
}
