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

import 'garden.dart';

void main() {
  group('ShellHeader', () {
    testShell('shows titles, or the search field while searching', (
      tester,
    ) async {
      final runtime = await show(tester);
      await tester.tapAndSettle(find.shellIcon('search'));
      expect(find.text('Garden'), findsNothing);
      expect(find.text('Find something'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'wat');
      await tester.pumpAndSettle();
      expect(runtime.query.value, 'wat');

      // The text may also come from outside
      runtime.query.value = 'mulch';
      await tester.pumpAndSettle();
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.controller.text, 'mulch');
    });

    testShell(
      'takes the focus only when the user has opened the search field',
      (tester) async {
        final runtime = await show(tester);
        runtime.tree.childByPath('/beds').data[UiSlot.search] = rent(
          search: 'all',
          searchIsOpen: true,
        )[UiSlot.search];
        final input = find.descendant(
          of: find.byType(ShellHeader),
          matching: find.byType(EditableText),
        );
        EditableText field() => tester.widget<EditableText>(input);

        // It is there with the place, without a keyboard
        runtime.shell.navigate('/beds');
        await tester.pumpAndSettle();
        expect(field().focusNode.hasFocus, isFalse);
        expect(tester.testTextInput.isVisible, isFalse);

        // Closed and opened again by the user
        await tester.tapAndSettle(find.shellIcon('search').last);
        expect(input, findsNothing);
        await tester.tapAndSettle(find.shellIcon('search'));
        expect(field().focusNode.hasFocus, isTrue);
      },
    );

    testShell('shows a dot for every step, which leads back', (tester) async {
      final semantics = tester.ensureSemantics();
      final runtime = await show(tester, at: '/setup');
      await tester.tapAndSettle(ear(isRight: true));
      await tester.tapAndSettle(ear(isRight: true));
      expect('${runtime.shell.navigation.uri}', '/setup/c');
      for (final label in ['First, done', 'Second, incomplete']) {
        expect(find.bySemanticsLabel(label), findsOneWidget);
      }
      await tester.tapAndSettle(find.bySemanticsLabel('First, done'));
      expect('${runtime.shell.navigation.uri}', '/setup/a');
      expect(find.bySemanticsLabel(RegExp('Third, ')), findsOneWidget);
      semantics.dispose();
    });

    testShell('paints again with another look', (tester) async {
      final runtime = await show(tester, at: '/beds');
      const color = Color(0xFF123456);
      await tester.pumpWidget(
        ShellApp(
          runtime: runtime,
          look: const ShadcnLook(
            theme: ShadcnShellTheme(
              colors: ShellColors(ear: color, hint: color, line: color),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.element(find.text('Mulch')).shellTheme.colors.ear, color);
    });
  });

  testShell('ShellEar runs the action of its corner', (tester) async {
    final runtime = await show(tester, at: '/beds');
    await tester.tapAndSettle(ear(isRight: false));
    expect('${runtime.shell.navigation.uri}', '/');
  });
}
