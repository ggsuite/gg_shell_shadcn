// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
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

    testShell('shows the count, and a button that clears a pinned field', (
      tester,
    ) async {
      final runtime = await show(tester);
      Json search({bool isPinned = false, String? count}) => {
        UiSlot.search: rent(
          search: 'all',
          searchIsPinned: isPinned,
          searchCount: count,
        )[UiSlot.search],
      };
      runtime.tree
          .childByPath('/beds')
          .data
          .addAll(search(isPinned: true, count: '3 / 28'));
      runtime.shell.navigate('/beds');
      await tester.pumpAndSettle();

      // It is there without a tap, instead of the title
      final input = find.byType(EditableText).first;
      EditableText field() => tester.widget<EditableText>(input);
      expect(find.text('3 / 28'), findsOneWidget);
      expect(find.text('Beds'), findsNothing);
      expect(find.shellAction('search'), findsNothing);
      expect(field().focusNode.hasFocus, isFalse);

      await tester.enterText(input, 'mulch');
      await tester.pumpAndSettle();
      expect(runtime.query.value, 'mulch');
      final clear = find.bySemanticsLabel('Clear the text');
      await tester.tapAndSettle(clear);
      expect(field().controller.text, '');
      expect(field().focusNode.hasFocus, isTrue);

      // One that is not pinned has a count, but no button of its own
      runtime.shell.navigate('/');
      await tester.pumpAndSettle();
      runtime.tree.childByPath('/beds').data.addAll(search(count: '28'));
      runtime.shell.navigate('/beds');
      await tester.pumpAndSettle();
      await tester.tapAndSettle(find.shellIcon('search'));
      expect(find.text('28'), findsOneWidget);
      expect(clear, findsNothing);
    });

    testShell('shows a dot for every step, all of them are one button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final runtime = await show(tester, at: '/setup');
      String uri() => '${runtime.shell.navigation.uri}';
      await tester.tapAndSettle(ear(isRight: true));
      await tester.tapAndSettle(ear(isRight: true));
      expect(uri(), '/setup/c');

      final dots = find.shellAction(StepsPage.action);
      expect(
        tester.getSemantics(dots),
        isSemantics(
          label: 'All steps',
          value: 'Setup, Step 3 of 3, 1 of 3 done',
          isButton: true,
        ),
      );

      // A tap on the text counts as well, and the left ear closes the page
      await tester.tapAndSettle(
        find.descendant(of: dots, matching: find.text('Setup')),
      );
      expect(uri(), '/setup/c?setup-steps=all');
      expect(find.text('All steps'), findsOneWidget);
      expect(
        find.descendant(of: ear(isRight: false), matching: find.shellIcon('x')),
        findsOneWidget,
      );
      await tester.tapAndSettle(ear(isRight: false));
      expect(uri(), '/setup/c');
      semantics.dispose();
    });

    testShell('shows a subtitle without steps as a text', (tester) async {
      final runtime = await show(tester);
      runtime.tree.childByPath('/beds').data[UiSlot.subtitle] = 'In spring';
      runtime.shell.navigate('/beds');
      await tester.pumpAndSettle();
      expect(find.text('In spring'), findsOneWidget);
      expect(find.shellAction(StepsPage.action), findsNothing);
    });

    testShell('says it with words where the dots do not fit', (tester) async {
      final runtime = await show(tester, at: '/setup');
      tester.view.physicalSize = const Size(250, 390);
      await tester.pumpAndSettle();
      expect(find.text('Setup · Step 1 of 3'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Dots without a page to open are no button
      final semantics = tester.ensureSemantics();
      runtime.tree.childByPath('/setup/setupSteps').parent = null;
      runtime.supply.refresh();
      await tester.pumpAndSettle();
      expect(find.shellAction(StepsPage.action), findsNothing);
      expect(
        find.semantics.byLabel('Setup, Step 1 of 3, 0 of 3 done'),
        findsOne,
      );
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
