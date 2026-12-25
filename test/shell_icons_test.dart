// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:gg_shell_test/gg_shell_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'garden.dart';

void main() {
  Future<SvgBundle> draw(WidgetTester tester, ShellIconBuilder icon) async {
    final bundle = SvgBundle();
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: bundle,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: Builder(
              builder: (context) => icon(context, 20, const Color(0xFFFF0000)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return bundle;
  }

  testWidgets('fontIcon(icon) draws an icon of a font', (tester) async {
    await draw(tester, fontIcon(LucideIcons.sprout));
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, LucideIcons.sprout);
    expect(icon.size, 20);
    expect(icon.color, const Color(0xFFFF0000));
  });

  testWidgets('svgIcon(asset) draws a file in the color of the shell', (
    tester,
  ) async {
    final bundle = await draw(tester, svgIcon('rose.svg'));
    expect(bundle.asked, ['rose.svg']);
    expect(tester.getSize(find.byType(SvgPicture)), const Size(20, 20));
    SvgPicture picture() => tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(picture().colorFilter, isNotNull);

    final other = await draw(
      tester,
      svgIcon('tulip.svg', package: 'flowers', isColored: true),
    );
    expect(other.asked, ['packages/flowers/tulip.svg']);
    expect(picture().colorFilter, isNull);
  });

  testWidgets('textIcon(text) draws characters', (tester) async {
    await draw(tester, textIcon('½'));
    expect(find.text('½'), findsOneWidget);
  });

  testShell('an app brings an SVG icon under an id', (tester) async {
    await show(tester);
    expect(
      find.descendant(
        of: find.shellIcon('garden.rose'),
        matching: find.byType(SvgPicture),
      ),
      findsOneWidget,
    );
  });

  test('shellIcons has the icons of all actions of a shell', () {
    for (final action in coreActionsOf(const ShellTexts()).values) {
      expect(shellIcons, contains(action.icon));
    }
  });
}
