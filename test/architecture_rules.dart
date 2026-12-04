// The layering rules of CLAUDE.md, as checks over the sources of lib/.
//
// This file holds the checker and the rules; test/architecture_test.dart
// runs them on the real tree and on small fixtures that prove each check
// catches what it should.
//
// A rule added later may list the files that break it when it is introduced
// (`known`): a new file breaking it fails the test, and so does a listed file
// that no longer breaks it, so a list only ever shrinks. Never add a file to
// a `known` list.

/// The name of the app's package, as written in `package:` imports.
const appPackage = 'package:trainlog_app/';

/// The sources of lib/, by path relative to the repo root (`lib/a/b.dart`).
///
/// Comments are removed, so a rule never trips on a word in a doc comment,
/// and every import is rewritten as the caller would have written it with a
/// `package:` URI, so a relative import cannot go round a rule.
class LibTree {
  LibTree(Map<String, String> sources)
    : _sources = {
        for (final e in sources.entries) e.key: stripComments(e.value),
      };

  final Map<String, String> _sources;
  final Map<String, List<String>> _imports = {};

  Iterable<String> get paths => _sources.keys;

  bool contains(String path) => _sources.containsKey(path);

  /// The source of [path] without its comments ('' when it is not in lib/).
  String source(String path) => _sources[path] ?? '';

  /// What [path] imports, exports or includes as a part: `dart:` and
  /// external `package:` URIs as written, files of the app as
  /// `package:trainlog_app/…` whether they were imported that way or with a
  /// relative path.
  List<String> imports(String path) => _imports[path] ??= [
    for (final uri in directiveUris(source(path))) canonicalUri(path, uri),
  ];

  bool importsAny(String path, List<String> prefixes) =>
      imports(path).any((i) => prefixes.any(i.startsWith));

  /// The files of lib/utils that [path] reaches: those it imports, and those
  /// they import in turn, as long as the chain stays in lib/utils.
  Set<String> utilsReachedFrom(String path) {
    final reached = <String>{};
    final queue = [path];
    while (queue.isNotEmpty) {
      for (final uri in imports(queue.removeLast())) {
        final file = libPath(uri);
        if (file != null && under(file, 'utils') && reached.add(file)) {
          queue.add(file);
        }
      }
    }
    return reached;
  }
}

final _blockCommentRe = RegExp(r'/\*[\s\S]*?\*/');

// `//` to the end of the line, except after a colon or a quote: the `//` of
// a URL in a string is not a comment.
final _lineCommentRe = RegExp(r'''(^|[^:'"])//.*$''', multiLine: true);

String stripComments(String source) => source
    .replaceAll(_blockCommentRe, '')
    .replaceAllMapped(_lineCommentRe, (m) => m.group(1)!);

// An import, export or part directive, up to its semicolon (it may be split
// over lines), and the strings in it: single or double quoted, and several
// for a conditional import.
final _directiveRe = RegExp(
  r'^[ \t]*(?:import|export|part)\s+([^;]+);',
  multiLine: true,
);
final _stringRe = RegExp(r'''r?(['"])(.*?)\1''');

/// The URI of every import, export and part directive of [source].
List<String> directiveUris(String source) => [
  for (final directive in _directiveRe.allMatches(source))
    // `part of 'x.dart';` names the owner, which already lists the part.
    if (!directive.group(1)!.startsWith(RegExp(r'of\b')))
      for (final uri in _stringRe.allMatches(directive.group(1)!))
        uri.group(2)!,
];

/// [uri] as imported from the file at [from], with relative paths turned
/// into `package:trainlog_app/…`.
String canonicalUri(String from, String uri) {
  if (uri.contains(':')) return uri;
  final segments = from.split('/')..removeLast();
  for (final part in uri.split('/')) {
    if (part == '..') {
      if (segments.isNotEmpty) segments.removeLast();
    } else if (part != '.' && part.isNotEmpty) {
      segments.add(part);
    }
  }
  final path = segments.join('/');
  return path.startsWith('lib/')
      ? '$appPackage${path.substring('lib/'.length)}'
      : uri;
}

/// The path under lib/ of a canonical [uri], or null for another package.
String? libPath(String uri) => uri.startsWith(appPackage)
    ? 'lib/${uri.substring(appPackage.length)}'
    : null;

bool under(String path, String dir) => path.startsWith('lib/$dir/');

class ArchRule {
  const ArchRule({
    required this.name,
    required this.why,
    required this.appliesTo,
    required this.breaks,
    this.known = const {},
  });

  final String name;
  final String why;

  /// Whether the rule looks at this file (path relative to the repo root).
  final bool Function(String path, LibTree tree) appliesTo;

  /// Whether the file breaks the rule.
  final bool Function(String path, LibTree tree) breaks;

  /// Files that broke the rule when it was introduced, to be fixed.
  final Set<String> known;

  /// The files of [tree] that break the rule, known or not.
  Set<String> breaking(LibTree tree) => {
    for (final path in tree.paths)
      if (appliesTo(path, tree) && breaks(path, tree)) path,
  };

  /// Compares [tree] with the `known` list. [ArchResult.added] and
  /// [ArchResult.fixed] must both be empty.
  ArchResult check(LibTree tree) {
    final found = breaking(tree);
    return ArchResult(
      rule: this,
      added: found.difference(known).toList()..sort(),
      fixed: known.difference(found).toList()..sort(),
    );
  }
}

class ArchResult {
  const ArchResult({
    required this.rule,
    required this.added,
    required this.fixed,
  });

  final ArchRule rule;

  /// Files that break the rule and are not in its `known` list.
  final List<String> added;

  /// Files of the `known` list that no longer break the rule (or are gone).
  final List<String> fixed;

  bool get ok => added.isEmpty && fixed.isEmpty;

  /// What to do, in words; empty when there is nothing to do.
  String get message => [
    if (added.isNotEmpty)
      '"${rule.name}" is broken by:\n'
          '${added.map((f) => '  $f').join('\n')}\n'
          '${rule.why}\n'
          'Fix these files; never add a file to a `known` list.',
    if (fixed.isNotEmpty)
      'Well done: these files no longer break "${rule.name}". Remove them '
          'from its `known` list in test/architecture_rules.dart:\n'
          '${fixed.map((f) => "  remove '$f' from known").join('\n')}',
  ].join('\n\n');
}

// ---------------------------------------------------------------------------
// What the rules look for
// ---------------------------------------------------------------------------

/// The view layers of the app.
const appUi = [
  '${appPackage}app/',
  '${appPackage}features/',
  '${appPackage}navigation/',
  '${appPackage}ui/',
  '${appPackage}widgets/',
];

const liquidGlass = 'package:liquid_glass_widgets/';

/// What lib/core may not import (rule 2).
bool forbiddenInCore(String uri) =>
    uri == 'package:flutter/cupertino.dart' ||
    uri.startsWith(liquidGlass) ||
    appUi.any(uri.startsWith);

/// What a controller may not import (rule 1): from Flutter, anything but
/// foundation.dart (material, cupertino, widgets, rendering, painting,
/// services…), dart:ui, the translations, Liquid Glass and the app's views.
bool forbiddenInController(String uri) =>
    (uri.startsWith('package:flutter/') &&
        uri != 'package:flutter/foundation.dart') ||
    uri == 'dart:ui' ||
    uri.startsWith('package:flutter_localizations/') ||
    uri.startsWith('${appPackage}l10n/') ||
    uri.startsWith(liquidGlass) ||
    appUi.any(uri.startsWith);

/// A controller is a `*_controller.dart` or `*_vm.dart` file of a feature,
/// or any file of a feature that declares a ChangeNotifier, whatever its
/// name.
bool isController(String path, LibTree tree) =>
    under(path, 'features') &&
    (path.endsWith('_controller.dart') ||
        path.endsWith('_vm.dart') ||
        _changeNotifierRe.hasMatch(tree.source(path)));

final _changeNotifierRe = RegExp(
  r'\bclass\s+\w+[^{;]*\b(?:extends|with)\b[^{;]*\bChangeNotifier\b',
);

/// A file in a `material/` folder, or the Material shell.
bool isMaterialSide(String path) =>
    path.contains('/material/') || path == 'lib/navigation/material_shell.dart';

/// A file in a `cupertino/` folder, or the Cupertino shell.
bool isCupertinoSide(String path) =>
    path.contains('/cupertino/') ||
    path == 'lib/navigation/cupertino_shell.dart';

/// Where the screens live: the rules about what a screen may do look there.
bool isScreenCode(String path) =>
    under(path, 'features') ||
    under(path, 'widgets') ||
    under(path, 'navigation');

/// A test of the design language, or of the platform standing for it.
final designCheckRe = RegExp(
  [
    // The app's own switches.
    r'\bAppPlatform\.(?:isApple|isMaterial|isMobile|design|nativeDesign|debugDesignOverride)\b',
    r'\bAppDesign\.of\(',
    // The shorthands of the adaptive helpers (AdaptiveIcons.isA…).
    r'\bAdaptive\w+\.(?:isA|isApple|isMaterial)\b',
    // Flutter's.
    r'\bdefaultTargetPlatform\b',
    r'\bTargetPlatform\.\w+',
    r'\bTheme\.of\([^()]*\)\.platform\b',
  ].join('|'),
);

/// dart:io's test of the three systems the two designs are drawn on.
/// (Platform.isWindows and isLinux are not design questions.)
final osCheckRe = RegExp(r'\bPlatform\.is(?:IOS|Android|MacOS)\b');

/// A Material dialog or sheet built by hand.
final materialDialogRe = RegExp(
  r'\b(?:showDialog|showGeneralDialog|showModalBottomSheet|AlertDialog|SimpleDialog)\b',
);

/// An iOS dialog, alert or action sheet built by hand: Cupertino's, or the
/// Liquid Glass package's.
final cupertinoDialogRe = RegExp(
  r'\b(?:showCupertinoDialog|showCupertinoModalPopup|showCupertinoSheet|'
  r'CupertinoAlertDialog|CupertinoActionSheet|GlassDialog|GlassActionSheet|'
  r'showGlassActionSheet)\b',
);

final snackBarRe = RegExp(r'\bshowSnackBar\(|\bSnackBar\(');

/// A font size or a colour written as a number.
final rawTokenRe = RegExp(r'\bfontSize\s*:\s*\d|\bColor\(\s*0x');

// ---------------------------------------------------------------------------
// The rules
// ---------------------------------------------------------------------------

ArchRule ruleNamed(String name) => rules.firstWhere((r) => r.name == name);

final rules = <ArchRule>[
  ArchRule(
    name: 'core-has-no-views',
    why:
        'Rule 2: lib/core (models, repository, API, providers) is shared by '
        'both designs: it must not depend on a view, on Cupertino widgets or '
        'on Liquid Glass.',
    appliesTo: (p, t) => under(p, 'core'),
    breaks: (p, t) => t.imports(p).any(forbiddenInCore),
  ),
  ArchRule(
    name: 'controllers-are-pure',
    why:
        'Rule 1: a controller (`*_controller.dart`, `*_vm.dart`, or any '
        'ChangeNotifier of a feature) holds state and actions for both '
        'views. From Flutter it imports foundation.dart only (no material, '
        'cupertino, widgets, rendering, painting or services, and no '
        'dart:ui); it imports no view of the app, no Liquid Glass and no '
        'translated text (l10n): it exposes state and error codes, the view '
        'turns them into words.',
    appliesTo: isController,
    breaks: (p, t) => t.imports(p).any(forbiddenInController),
    known: {'lib/features/settings/settings_controller.dart'},
  ),
  ArchRule(
    name: 'no-views-through-utils',
    why:
        'Rules 1 and 2: lib/utils is no way round them. What lib/core or a '
        'controller may not import, it may not reach through a file of '
        'lib/utils either (directly, or through another file of lib/utils): '
        'utils/platform_utils.dart, which imports cupertino.dart and '
        'ui/design.dart, is out for both, and so is, for a controller, any '
        'utils file that imports material.dart or widgets.dart. Move what '
        'the core or the controller needs to a file without those imports.',
    appliesTo: (p, t) => under(p, 'core') || isController(p, t),
    breaks: (p, t) {
      final forbidden = under(p, 'core')
          ? forbiddenInCore
          : forbiddenInController;
      return t.utilsReachedFrom(p).any((u) => t.imports(u).any(forbidden));
    },
    known: {
      'lib/core/data/models/country_detail.dart',
      'lib/core/data/models/trip_visibility.dart',
      'lib/core/data/models/trips.dart',
      'lib/core/providers/polyline_provider.dart',
      'lib/core/providers/settings_provider.dart',
      'lib/core/providers/statistics_provider.dart',
      'lib/core/providers/trainlog_provider.dart',
      'lib/core/services/api/stations_api.dart',
      'lib/features/settings/settings_controller.dart',
      'lib/features/trips_add/add_trip_wizard_controller.dart',
      'lib/features/trips_add/check_route_step_controller.dart',
      'lib/features/trips_add/when_step_controller.dart',
    },
  ),
  ArchRule(
    name: 'glass-only-in-ui',
    why:
        'Rule 3: Liquid Glass is iOS only: liquid_glass_widgets is imported '
        'in lib/ui/cupertino (the iOS components) and lib/ui/adaptive (the '
        'facades that draw them on iOS), plus main.dart, which starts it. '
        'Screens use those components, so a Material view cannot reach a '
        'glass widget by mistake.',
    appliesTo: (p, t) =>
        p != 'lib/main.dart' &&
        !under(p, 'ui/cupertino') &&
        !under(p, 'ui/adaptive'),
    breaks: (p, t) => t.importsAny(p, [liquidGlass]),
  ),
  ArchRule(
    name: 'views-do-not-mix',
    why:
        'Rule 4: a file in a material/ folder never imports one in a '
        'cupertino/ folder, and the other way round. The same goes for the '
        'two shells: material_shell.dart imports neither a cupertino/ '
        'folder nor cupertino_shell.dart, and cupertino_shell.dart neither '
        'a material/ folder nor material_shell.dart.',
    appliesTo: (p, t) => isMaterialSide(p) || isCupertinoSide(p),
    breaks: (p, t) {
      final isOtherSide = isMaterialSide(p) ? isCupertinoSide : isMaterialSide;
      return t.imports(p).map(libPath).nonNulls.any(isOtherSide);
    },
  ),
  ArchRule(
    name: 'no-platform-checks-in-screens',
    why:
        'Rule 5: screens do not test the platform or the design: each picks '
        'its view with PlatformView (byDesign for a dialog or a sheet, '
        'PlatformAppBar for an app bar), and the Material and iOS views live '
        'in their own material/ and cupertino/ folders. That covers '
        'AppPlatform (isApple, isMaterial, isMobile, design, nativeDesign, '
        'debugDesignOverride), AppDesign.of, the `isA` / `isApple` '
        'shorthands of the Adaptive… helpers, defaultTargetPlatform, '
        'TargetPlatform and Theme.of(context).platform, in lib/features, '
        'lib/widgets, lib/navigation, lib/app and lib/utils; and '
        'Platform.isIOS / isAndroid / isMacOS in the first four (lib/utils '
        'may ask the system for what is not design: the user agent, the '
        'location settings). lib/app/app_root.dart is the one exception: '
        'it picks MaterialApp or CupertinoApp from AppPlatform.design.',
    appliesTo: (p, t) =>
        p != 'lib/app/app_root.dart' &&
        (isScreenCode(p) || under(p, 'app') || under(p, 'utils')),
    breaks: (p, t) =>
        designCheckRe.hasMatch(t.source(p)) ||
        (!under(p, 'utils') && osCheckRe.hasMatch(t.source(p))),
    known: {
      'lib/app/home_gate.dart',
      'lib/features/trips/trips_page.dart',
      'lib/utils/platform_utils.dart',
      'lib/utils/text_utils.dart',
    },
  ),
  ArchRule(
    name: 'dialogs-are-adaptive',
    why:
        'Rule 6: dialogs, alerts, action sheets and sheets go through '
        'lib/ui/adaptive (AdaptiveDialog, showAdaptiveContentSheet…). '
        'Screens never call showCupertinoDialog, showCupertinoModalPopup, '
        'CupertinoAlertDialog, CupertinoActionSheet or the Liquid Glass '
        'package\'s dialogs themselves, not even in a cupertino/ folder. '
        'showDialog, showGeneralDialog, showModalBottomSheet, AlertDialog '
        'and SimpleDialog are allowed only in a material/ folder and in the '
        'Material shell, which iOS never draws.',
    appliesTo: (p, t) => isScreenCode(p),
    breaks: (p, t) =>
        cupertinoDialogRe.hasMatch(t.source(p)) ||
        (!isMaterialSide(p) && materialDialogRe.hasMatch(t.source(p))),
    known: {
      'lib/features/trips/search_filter_sheet/trips_search_filter_sheet.dart',
      'lib/features/trips_add/steps/add_trip_check_route_step.dart',
      'lib/features/trips_add/steps/add_trip_when_step.dart',
      'lib/features/trips_add/widgets/relative_date_time_picker_dialog.dart',
      'lib/features/trips_edit_copy/edit_trip_path_page.dart',
    },
  ),
  ArchRule(
    name: 'no-raw-tokens-in-ios-views',
    why:
        'Rule 8: no raw `fontSize: 15` or `Color(0x…)` in an iOS view '
        '(a cupertino/ folder of lib/features or lib/widgets, and '
        'lib/ui/cupertino): take them from lib/ui/tokens or the theme.',
    appliesTo: (p, t) =>
        p.contains('/cupertino/') &&
        (under(p, 'features') || under(p, 'widgets') || under(p, 'ui')),
    breaks: (p, t) => rawTokenRe.hasMatch(t.source(p)),
    known: {
      'lib/features/settings/widgets/cupertino/settings_cupertino.dart',
      'lib/features/statistics/cupertino/statistics_cupertino_view.dart',
      'lib/features/statistics/cupertino/statistics_table_cupertino.dart',
      'lib/features/trips/search_filter_sheet/cupertino/group_picker_cupertino.dart',
      'lib/features/trips/search_filter_sheet/cupertino/when_section_cupertino.dart',
      'lib/features/trips_add/cupertino/widgets/glass_search_page.dart',
      'lib/features/trips_edit_copy/widgets/cupertino/section_chip_cupertino.dart',
      'lib/ui/cupertino/glass_date_popover.dart',
      'lib/ui/cupertino/glass_filter_parts.dart',
      'lib/ui/cupertino/glass_menu_parts.dart',
      'lib/ui/cupertino/glass_pop_up_button.dart',
      'lib/ui/cupertino/liquid_glass.dart',
    },
  ),
  ArchRule(
    name: 'messages-are-adaptive',
    why:
        'Rule 9: a short message goes through AdaptiveInformationMessage '
        '(lib/ui/adaptive), which shows a SnackBar on Android and a toast on '
        'iOS. Screens never call showSnackBar or build a SnackBar '
        'themselves; only a material/ folder and the Material shell may.',
    appliesTo: (p, t) => isScreenCode(p) && !isMaterialSide(p),
    breaks: (p, t) => snackBarRe.hasMatch(t.source(p)),
  ),
];
