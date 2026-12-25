// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:gg_shell_test/gg_shell_test.dart';

import 'garden.dart';

void main() {
  group('ShellScreen', () {
    testShell('shows the help of what is touched', (tester) async {
      await show(tester, at: '/beds');
      Finder help(String text) => find.textContaining(text, findRichText: true);
      expect(help('All beds'), findsOneWidget);
      await tester.tapAndSettle(find.text('Water'));
      expect(help('How much water'), findsOneWidget);
    });

    testShell('keeps the content away from the camera of a phone', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(left: 59);
      await show(tester);
      expect(ShellScreen.edgeOf(tester.element(find.byType(ShellHeader))), 59);
      // The corner buttons stay in the corners
      expect(tester.getTopRight(ear(isRight: true)).dx, 844);
    });

    testShell('gives the room of the footer away for the keyboard', (
      tester,
    ) async {
      await show(tester, at: '/beds');
      expect(find.textContaining('All beds', findRichText: true), findsOne);
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      await tester.pumpAndSettle();
      expect(find.textContaining('All beds', findRichText: true), findsNothing);
    });

    testShell('asks a question before something is destroyed', (tester) async {
      final runtime = await show(tester, at: '/beds');
      final beds = runtime.tree.childByPath('/beds');
      Future<void> ask() async {
        runtime.shell.run('clear');
        await tester.pumpAndSettle();
      }

      await ask();
      // A tap on the question itself is no answer, one beside it is
      await tester.tapAndSettle(find.text('Clear the bed?'));
      expect(runtime.shell.prompt, isNotNull);
      await tester.tapAt(const Offset(10, 200));
      await tester.pumpAndSettle();
      expect(runtime.shell.prompt, isNull);

      await ask();
      await tester.tapAndSettle(find.text('No'));
      expect(UiNode(beds).values['water'], 30);
      await ask();
      await tester.tapAndSettle(find.text('Yes'));
      expect(UiNode(beds).values['water'], 0);
    });

    testShell('shows for a moment that it is controlled from outside', (
      tester,
    ) async {
      final runtime = await show(tester);
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.shellIcon('bot'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      expect(opacity(), 0);
      final remote = ShellRemote(runtime.scope);
      final answer = remote.navigate('/beds');
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect((await answer)['isOk'], isTrue);
      expect(opacity(), 1);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(opacity(), 0);
      remote.dispose();
    });
  });
}
