// Checks the layering rules described in CLAUDE.md on every file under lib/.
// The rules and the checker are in architecture_rules.dart.
//
// The first group runs the rules on lib/. The second one proves the checker
// on small made-up sources: that each rule catches what it is there for.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'architecture_rules.dart';

/// The files of [files] (path: source) that break the rule called [rule].
Set<String> _breaking(String rule, Map<String, String> files) =>
    ruleNamed(rule).breaking(LibTree(files));

void main() {
  group('lib/', () {
    final tree = LibTree({
      for (final file
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')))
        if (!file.path.replaceAll(r'\', '/').startsWith('lib/l10n/'))
          file.path.replaceAll(r'\', '/'): file.readAsStringSync(),
    });

    for (final rule in rules) {
      test(rule.name, () {
        final result = rule.check(tree);
        if (!result.ok) fail(result.message);
      });
    }
  });

  group('checker:', () {
    test('reads single and double quoted imports, exports and parts', () {
      expect(
        directiveUris('''
import 'package:a/a.dart';
import "package:b/b.dart" as b;
export "c.dart";
export 'd.dart' show D;
part 'e.g.dart';
part of 'owner.dart';
import 'package:f/f.dart'
    show F,
         G;
import 'io.dart' if (dart.library.html) "web.dart";
'''),
        [
          'package:a/a.dart',
          'package:b/b.dart',
          'c.dart',
          'd.dart',
          'e.g.dart',
          'package:f/f.dart',
          'io.dart',
          'web.dart',
        ],
      );
    });

    test('turns a relative import into its package: URI', () {
      String from(String uri) =>
          canonicalUri('lib/features/map/material/map_view.dart', uri);

      expect(from('dart:io'), 'dart:io');
      expect(
        from('package:flutter/material.dart'),
        'package:flutter/material.dart',
      );
      expect(
        from('map_bar.dart'),
        '${appPackage}features/map/material/map_bar.dart',
      );
      expect(
        from('./map_bar.dart'),
        '${appPackage}features/map/material/map_bar.dart',
      );
      expect(
        from('../cupertino/map_view.dart'),
        '${appPackage}features/map/cupertino/map_view.dart',
      );
      expect(
        from('../../../utils/platform_utils.dart'),
        '${appPackage}utils/platform_utils.dart',
      );
    });

    test('ignores comments, but not the // of a URL', () {
      final tree = LibTree({
        'lib/features/a/a_page.dart': '''
// import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
/// Do not test AppPlatform.isApple here.
/* showDialog( */
const site = 'https://trainlog.me'; final x = AppPlatform.isApple;
''',
      });
      const path = 'lib/features/a/a_page.dart';

      expect(tree.imports(path), isEmpty);
      expect(tree.source(path), isNot(contains('Do not test')));
      expect(tree.source(path), isNot(contains('showDialog')));
      expect(tree.source(path), contains("'https://trainlog.me'"));
      expect(
        _breaking('no-platform-checks-in-screens', {path: tree.source(path)}),
        {path},
      );
    });

    test('a known file that no longer breaks its rule is reported', () {
      final rule = ArchRule(
        name: 'no-foo',
        why: 'Foo is out.',
        appliesTo: (p, t) => true,
        breaks: (p, t) => t.source(p).contains('foo'),
        known: {'lib/still.dart', 'lib/fixed.dart', 'lib/deleted.dart'},
      );
      final result = rule.check(
        LibTree({
          'lib/still.dart': 'foo',
          'lib/fixed.dart': 'bar',
          'lib/new.dart': 'foo',
          'lib/fine.dart': 'bar',
        }),
      );

      expect(result.ok, isFalse);
      expect(result.added, ['lib/new.dart']);
      expect(result.fixed, ['lib/deleted.dart', 'lib/fixed.dart']);
      expect(result.message, contains("remove 'lib/fixed.dart' from known"));
      expect(result.message, contains("remove 'lib/deleted.dart' from known"));
      expect(result.message, contains('  lib/new.dart'));
      expect(result.message, contains('Foo is out.'));

      final clean = rule.check(LibTree({'lib/still.dart': 'foo'}));
      expect(clean.added, isEmpty);
      expect(clean.fixed, ['lib/deleted.dart', 'lib/fixed.dart']);
    });

    test('no rule lists a known file twice or a file outside lib/', () {
      for (final rule in rules) {
        expect(
          rule.known.where(
            (f) => !f.startsWith('lib/') || !f.endsWith('.dart'),
          ),
          isEmpty,
          reason: rule.name,
        );
      }
      expect(rules.map((r) => r.name).toSet(), hasLength(rules.length));
    });

    test('core-has-no-views: double quotes, relative imports, exports', () {
      expect(
        _breaking('core-has-no-views', {
          'lib/core/a.dart': 'import "package:flutter/cupertino.dart";',
          'lib/core/data/b.dart': "import '../../ui/design.dart';",
          'lib/core/c.dart': 'export "../widgets/x.dart";',
          'lib/core/d.dart':
              "import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';",
          'lib/core/ok.dart': '''
import 'package:flutter/material.dart';
import 'data/b.dart';
import "../utils/date_utils.dart";
''',
          'lib/features/x/x.dart': "import 'package:flutter/cupertino.dart';",
        }),
        {
          'lib/core/a.dart',
          'lib/core/data/b.dart',
          'lib/core/c.dart',
          'lib/core/d.dart',
        },
      );
    });

    test(
      'controllers-are-pure: foundation only, no l10n, any ChangeNotifier',
      () {
        const dir = 'lib/features/x';
        expect(
          _breaking('controllers-are-pure', {
            '$dir/a_controller.dart': 'import "package:flutter/material.dart";',
            '$dir/b_controller.dart': "import 'package:flutter/services.dart';",
            '$dir/c_controller.dart':
                "import 'package:flutter/rendering.dart';",
            '$dir/d_controller.dart': "import 'package:flutter/painting.dart';",
            '$dir/e_controller.dart': "import 'dart:ui';",
            '$dir/f_vm.dart':
                "import 'package:trainlog_app/l10n/app_localizations.dart';",
            '$dir/g_controller.dart':
                "import '../../l10n/app_localizations.dart';",
            '$dir/h_controller.dart': "import 'material/x_view.dart';",
            // Not named as a controller, but it is one.
            '$dir/x_state.dart': '''
import 'package:flutter/widgets.dart';
class XState extends ChangeNotifier {}
''',
            '$dir/x_model.dart': '''
import 'package:flutter/widgets.dart';
class XModel extends Base<int> with ChangeNotifier {}
''',
            '$dir/ok_controller.dart': '''
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import '../../utils/debounced_search.dart';
class OkController extends ChangeNotifier {}
''',
            // A view may import what it wants, and may hold a notifier field.
            '$dir/x_view.dart': '''
import 'package:flutter/material.dart';
class XView extends StatelessWidget { final ChangeNotifier n; }
''',
          }),
          {
            '$dir/a_controller.dart',
            '$dir/b_controller.dart',
            '$dir/c_controller.dart',
            '$dir/d_controller.dart',
            '$dir/e_controller.dart',
            '$dir/f_vm.dart',
            '$dir/g_controller.dart',
            '$dir/h_controller.dart',
            '$dir/x_state.dart',
            '$dir/x_model.dart',
          },
        );
      },
    );

    test(
      'no-views-through-utils: follows lib/utils, each layer its own ban',
      () {
        expect(
          _breaking('no-views-through-utils', {
            'lib/utils/platform_utils.dart': '''
import 'package:flutter/cupertino.dart';
import 'package:trainlog_app/ui/design.dart';
''',
            // Reaches platform_utils through another utils file.
            'lib/utils/text_utils.dart': "import 'platform_utils.dart';",
            'lib/utils/date_utils.dart':
                "import 'package:flutter/material.dart';",
            'lib/utils/pure.dart': "import 'dart:math';",

            'lib/core/a.dart':
                "import 'package:trainlog_app/utils/platform_utils.dart';",
            'lib/core/data/b.dart': 'import "../../utils/text_utils.dart";',
            // lib/core may import material.dart, so also through utils.
            'lib/core/ok.dart': '''
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/pure.dart';
''',
            // A controller may not.
            'lib/features/x/a_controller.dart':
                "import 'package:trainlog_app/utils/date_utils.dart';",
            'lib/features/x/b_controller.dart':
                "import '../../utils/text_utils.dart';",
            'lib/features/x/ok_controller.dart':
                "import 'package:trainlog_app/utils/pure.dart';",
            // Only core and controllers are held to it.
            'lib/features/x/x_page.dart':
                "import 'package:trainlog_app/utils/platform_utils.dart';",
          }),
          {
            'lib/core/a.dart',
            'lib/core/data/b.dart',
            'lib/features/x/a_controller.dart',
            'lib/features/x/b_controller.dart',
          },
        );
      },
    );

    test('glass-only-in-ui', () {
      const glass =
          'import "package:liquid_glass_widgets/liquid_glass_widgets.dart";';
      expect(
        _breaking('glass-only-in-ui', {
          'lib/main.dart': glass,
          'lib/ui/cupertino/a.dart': glass,
          'lib/ui/adaptive/b.dart': glass,
          'lib/ui/tokens/c.dart': glass,
          'lib/features/x/cupertino/d.dart': glass,
          'lib/utils/e.dart': glass,
        }),
        {
          'lib/ui/tokens/c.dart',
          'lib/features/x/cupertino/d.dart',
          'lib/utils/e.dart',
        },
      );
    });

    test('views-do-not-mix: relative imports and the two shells', () {
      expect(
        _breaking('views-do-not-mix', {
          'lib/features/x/material/a.dart': "import '../cupertino/a.dart';",
          'lib/features/x/cupertino/a.dart':
              'import "package:trainlog_app/features/x/material/a.dart";',
          'lib/features/x/material/b.dart':
              "import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';",
          'lib/features/x/material/c.dart':
              "import 'package:trainlog_app/navigation/cupertino_shell.dart';",
          'lib/navigation/material_shell.dart':
              "import '../features/x/cupertino/a.dart';",
          'lib/navigation/cupertino_shell.dart':
              "import 'material_shell.dart';",
          'lib/features/x/material/ok.dart': '''
import 'a.dart';
import 'package:flutter/material.dart';
import '../x_controller.dart';
''',
          'lib/features/x/cupertino/ok.dart': '''
import 'a.dart';
import 'package:flutter/cupertino.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
''',
          // The entry picks the two views: it imports both.
          'lib/features/x/x.dart': '''
import 'material/a.dart';
import 'cupertino/a.dart';
''',
          'lib/navigation/platform_shell.dart': '''
import 'material_shell.dart';
import 'cupertino_shell.dart';
''',
        }),
        {
          'lib/features/x/material/a.dart',
          'lib/features/x/cupertino/a.dart',
          'lib/features/x/material/b.dart',
          'lib/features/x/material/c.dart',
          'lib/navigation/material_shell.dart',
          'lib/navigation/cupertino_shell.dart',
        },
      );
    });

    test('no-platform-checks-in-screens: every way to ask', () {
      const checks = [
        'AppPlatform.isApple',
        'AppPlatform.isMaterial',
        'AppPlatform.isMobile',
        'AppPlatform.design',
        'AppPlatform.nativeDesign',
        'AppPlatform.debugDesignOverride = null',
        'AppDesign.of(context)',
        'AdaptiveIcons.isA',
        'AdaptiveThemeColor.isA',
        'AdaptiveTextStyle.isA',
        'AdaptiveWidgetBase.isApple',
        'Platform.isIOS',
        'Platform.isAndroid',
        'Platform.isMacOS',
        'defaultTargetPlatform',
        'TargetPlatform.iOS',
        'Theme.of(context).platform',
      ];
      for (final dir in ['features/x', 'widgets', 'navigation', 'app']) {
        for (final check in checks) {
          final path = 'lib/$dir/a.dart';
          expect(
            _breaking('no-platform-checks-in-screens', {
              path: 'final a = $check;',
            }),
            {path},
            reason: '$check in $path',
          );
        }
      }

      expect(
        _breaking('no-platform-checks-in-screens', {
          // What a screen is meant to write.
          'lib/features/x/x.dart': '''
PlatformView(material: (_) => A(), cupertino: (_) => B());
byDesign(context, material: () {}, cupertino: () {});
final icon = AdaptiveIcons.delete;
final windows = Platform.isWindows || Platform.isLinux;
''',
          // The one place that picks the app from the design.
          'lib/app/app_root.dart': 'final design = AppPlatform.design;',
          // Not screens.
          'lib/core/a.dart': 'final a = Platform.isIOS;',
          'lib/ui/design.dart': 'AppPlatform.design;',
          // lib/utils may ask the system, but not the design.
          'lib/utils/app_user_agent.dart': 'if (Platform.isAndroid) {}',
          'lib/utils/text_utils.dart': 'if (AppPlatform.isMobile) {}',
          'lib/utils/icons.dart': 'final i = AdaptiveIcons.isA ? 1 : 2;',
        }),
        {'lib/utils/text_utils.dart', 'lib/utils/icons.dart'},
      );
    });

    test(
      'dialogs-are-adaptive: Material ones only in material/, iOS ones nowhere',
      () {
        const material = [
          'showDialog<bool>(context: context)',
          'showGeneralDialog(context: context)',
          'showModalBottomSheet(context: context)',
          'AlertDialog(title: t)',
          'SimpleDialog()',
        ];
        const cupertino = [
          'showCupertinoDialog(context: context)',
          'showCupertinoModalPopup(context: context)',
          'CupertinoAlertDialog()',
          'CupertinoActionSheet()',
          'GlassDialog.show(context)',
          'showGlassActionSheet(context)',
        ];
        const screens = [
          'lib/features/x/x_page.dart',
          'lib/features/x/cupertino/x_view.dart',
          'lib/widgets/x.dart',
          'lib/navigation/cupertino_shell.dart',
        ];
        const materialSide = [
          'lib/features/x/material/x_view.dart',
          'lib/widgets/material/x.dart',
          'lib/navigation/material_shell.dart',
        ];

        for (final call in [...material, ...cupertino]) {
          for (final path in screens) {
            expect(
              _breaking('dialogs-are-adaptive', {path: 'f() => $call;'}),
              {path},
              reason: '$call in $path',
            );
          }
        }
        for (final path in materialSide) {
          for (final call in material) {
            expect(
              _breaking('dialogs-are-adaptive', {path: 'f() => $call;'}),
              isEmpty,
              reason: '$call in $path',
            );
          }
          for (final call in cupertino) {
            expect(
              _breaking('dialogs-are-adaptive', {path: 'f() => $call;'}),
              {path},
              reason: '$call in $path',
            );
          }
        }

        expect(
          _breaking('dialogs-are-adaptive', {
            'lib/features/x/x_page.dart': '''
AdaptiveDialog.show(context);
showAdaptiveContentSheet(context: context);
showDatePicker(context: context);
''',
            // Where the dialogs are built.
            'lib/ui/adaptive/adaptive_dialog.dart':
                'showDialog(); GlassDialog();',
            'lib/ui/cupertino/liquid_glass.dart': 'showGlassActionSheet();',
          }),
          isEmpty,
        );
      },
    );

    test('no-raw-tokens-in-ios-views', () {
      expect(
        _breaking('no-raw-tokens-in-ios-views', {
          'lib/features/x/cupertino/a.dart': 'TextStyle(fontSize: 15)',
          'lib/features/x/cupertino/b.dart': 'TextStyle(fontSize:13.5)',
          'lib/features/x/cupertino/c.dart': 'const c = Color(0xFFFFB300);',
          'lib/ui/cupertino/d.dart': 'const c = Color( 0x1F000000);',
          'lib/widgets/cupertino/e.dart': 'TextStyle(fontSize: 11)',
          'lib/features/x/cupertino/ok.dart': '''
TextStyle(fontSize: AppTheme.bodySize, color: AppColors.amber);
TextStyle(fontSize: size);
final c = Color(value);
''',
          // Android is not held to it, and the tokens are where they live.
          'lib/features/x/material/f.dart': 'TextStyle(fontSize: 15)',
          'lib/ui/tokens/app_colors.dart': 'const c = Color(0xFFFFB300);',
          'lib/features/x/x_page.dart': 'TextStyle(fontSize: 15)',
        }),
        {
          'lib/features/x/cupertino/a.dart',
          'lib/features/x/cupertino/b.dart',
          'lib/features/x/cupertino/c.dart',
          'lib/ui/cupertino/d.dart',
          'lib/widgets/cupertino/e.dart',
        },
      );
    });

    test('messages-are-adaptive: a SnackBar only in material/', () {
      const bar = 'ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: t));';
      expect(
        _breaking('messages-are-adaptive', {
          'lib/features/x/x_page.dart': bar,
          'lib/features/x/cupertino/x_view.dart': 'const SnackBar(content: t)',
          'lib/widgets/x.dart': bar,
          'lib/navigation/cupertino_shell.dart': bar,
          'lib/features/x/material/x_view.dart': bar,
          'lib/widgets/material/x.dart': bar,
          'lib/navigation/material_shell.dart': bar,
          'lib/ui/adaptive/adaptive_information_message.dart': bar,
          'lib/features/x/ok.dart':
              'AdaptiveInformationMessage.showInfo(context, text);',
        }),
        {
          'lib/features/x/x_page.dart',
          'lib/features/x/cupertino/x_view.dart',
          'lib/widgets/x.dart',
          'lib/navigation/cupertino_shell.dart',
        },
      );
    });
  });
}
