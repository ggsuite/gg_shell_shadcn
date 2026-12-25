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

/// Another frame around the same controls
class _TitleBelow extends ShadcnLook {
  const _TitleBelow();

  @override
  Widget buildFrame(BuildContext context, Widget pages) => Column(
    children: [
      Expanded(child: pages),
      const Text('MY FRAME'),
    ],
  );
}

void main() {
  group('ShadcnLook', () {
    testShell('draws everything the garden needs', (tester) async {
      final runtime = await show(tester);
      expect(missingInLook(runtime, const ShadcnLook()), isEmpty);
      expect(find.text('Garden'), findsOneWidget);
      expect(find.byType(ShellEar), findsNWidgets(2));
    });

    testShell('keeps the controls when the frame is another one', (
      tester,
    ) async {
      final runtime = await show(
        tester,
        look: const _TitleBelow(),
        at: '/beds',
      );
      expect(find.text('MY FRAME'), findsOneWidget);
      expect(find.byType(ShellHeader), findsNothing);
      await tester.tapAndSettle(find.byType(ShadSwitch));
      expect(UiValue(runtime.tree.childByPath('/beds/mulch')).value, isTrue);
    });

    testShell('uses the colors and the type it is given', (tester) async {
      const colors = ShellColors(
        background: Color(0xFFFFFFFF),
        text: Color(0xFF101010),
      );
      const look = ShadcnLook(
        theme: ShadcnShellTheme(
          colors: colors,
          type: ShellType(
            family: 'Serif',
            title: ShellFont(size: 20, weight: FontWeight.w300),
          ),
        ),
      );
      await show(tester, look: look, at: '/beds');
      final title = tester.widget<Text>(find.text('Beds')).style!;
      expect(title.fontFamily, 'Serif');
      expect(title.fontSize, 20);
      expect(title.color, colors.text);
      final context = tester.element(find.text('Mulch'));
      expect(ShadTheme.of(context).brightness, Brightness.light);
      expect(ShadTheme.of(context).colorScheme.background, colors.background);
      expect(look.backgroundOf(context), colors.background);
    });

    testShell('a dialog lets touches through only if it says so', (
      tester,
    ) async {
      for (final (shows, expected) in [(false, isNull), (true, isTrue)]) {
        final runtime = await show(
          tester,
          module: TestGarden(showsBehind: shows),
          at: '/beds/info',
        );
        expect(find.text('Info text'), findsOneWidget);
        await tester.tap(
          find.byType(ShadSwitch, skipOffstage: false),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        final mulch = runtime.tree.childByPath('/beds');
        expect(UiNode(mulch).values['mulch'], expected);
      }
    });
  });
}
