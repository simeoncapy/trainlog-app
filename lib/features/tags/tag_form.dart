import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/features/tags/cupertino/tag_form_cupertino.dart';
import 'package:trainlog_app/features/tags/material/tag_form_material.dart';
import 'package:trainlog_app/features/tags/tag_form_controller.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/ui/design.dart';

/// Opens the form of a new tag, or of [edited]: a page on Android, a form
/// sheet on iOS. Resolves to the id of the tag saved, or null.
Future<int?> showTagForm(
  BuildContext context, {
  Tag? edited,
  String name = '',
}) {
  Widget provide(BuildContext context, Widget child) => ChangeNotifierProvider(
    create: (context) => TagFormController(
      context.read<TagsProvider>(),
      edited: edited,
      name: name,
    ),
    child: child,
  );
  return byDesign(
    context,
    material: () => Navigator.of(context).push(
      AdaptivePageRoute.route<int>((c) => provide(c, const TagFormMaterial())),
    ),
    cupertino: () => showAppleFormSheet<int>(
      context: context,
      builder: (c) => provide(c, const TagFormCupertino()),
    ),
  );
}
