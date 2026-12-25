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
import 'package:shadcn_ui/shadcn_ui.dart';

import 'garden.dart';

void main() {
  group('controls', () {
    testShell('switch, slider and text field change the value', (tester) async {
      final runtime = await show(tester, at: '/beds');
      final beds = runtime.tree.childByPath('/beds');
      Object? value(String key) => UiNode(beds).values[key];

      await tester.tapAndSettle(find.byType(ShadSwitch));
      expect(value('mulch'), isTrue);

      // A drag is one step in the history
      await tester.drag(find.byType(ShadSlider), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(value('water'), isNot(30));
      runtime.shell.undo();
      await tester.pumpAndSettle();
      expect(value('water'), 30);
      expect(find.text('30 l'), findsOneWidget);
      runtime.shell.setValue(runtime.tree.childByPath('/beds/water'), 30.5);
      await tester.pumpAndSettle();
      expect(find.text('30.50 l'), findsOneWidget);
      runtime.shell.edit(() => beds.remove('./#values/water'));
      await tester.pumpAndSettle();
      expect(find.text(' l'), findsOneWidget);

      await tester.ensureVisible(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'East');
      await tester.pumpAndSettle();
      expect(value('name'), 'East');
      runtime.shell.undo();
      await tester.pumpAndSettle();
      expect(find.text('South'), findsOneWidget);
    });

    testShell('a choice is shown as segments, grid or list', (tester) async {
      final runtime = await show(tester, at: '/beds/rose');
      final rose = runtime.tree.childByPath('/beds/rose');
      for (final (option, key, value) in [
        ('Clay', 'soil', 'clay'),
        ('7', 'row', 7),
        ('Half shade', 'sun', 'half'),
      ]) {
        await tester.ensureVisible(find.text(option));
        await tester.tapAndSettle(find.text(option));
        expect(UiNode(rose).values[key], value);
      }
    });

    testShell('a value says where it comes from', (tester) async {
      final runtime = await show(tester, at: '/beds/rose');
      final rose = runtime.tree.childByPath('/beds/rose');
      // The soil of the rose is the one of the beds
      expect(find.textContaining('Beds'), findsWidgets);
      await tester.tapAndSettle(find.text('Clay'));
      final own = pickText(ShellText.ownValue.shipped, ['en']);
      expect(find.text(own), findsOneWidget);
      await tester.tapAndSettle(find.text(own));
      expect(UiNode(rose).values, isEmpty);
    });

    testShell('a trigger asks, or says why it is not possible', (tester) async {
      final runtime = await show(tester, at: '/beds');
      await tester.ensureVisible(find.text('Never'));
      await tester.tapAndSettle(find.text('Never'));
      expect(find.text('It is winter'), findsOneWidget);
      // A tap anywhere closes the hint
      await tester.tapAndSettle(find.shellIcon('garden.rose'));
      expect(find.text('It is winter'), findsNothing);
      await tester.tapAndSettle(find.text('Clear it'));
      expect(runtime.shell.prompt, isNotNull);
      expect(find.text('A note'), findsOneWidget);
    });

    testShell('ElementButton is a trigger with an icon only', (tester) async {
      final runtime = await show(tester);
      runtime.views['start'] = (_, _) =>
          Center(child: ElementButton(runtime.tree.childByPath('/beds/clear')));
      runtime.shell.navigate('/beds');
      await tester.pumpAndSettle();
      runtime.shell.navigate('/');
      await tester.pumpAndSettle();
      expect(find.byType(ElementButton), findsOneWidget);
      expect(find.text('Clear it'), findsNothing);
    });
  });
}
