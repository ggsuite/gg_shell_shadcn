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
import 'package:gg_tree/gg_tree.dart';

import 'garden.dart';

/// A list of plants with a menu
class _Plants extends AppModule {
  const _Plants();

  @override
  String get key => 'plants';

  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: 'Plants',
    view: 'list',
    rents: rent(
      menuGlobal: [
        ['about'],
      ],
    ),
    children: [
      Ui.page(
        'list',
        label: 'List',
        values: {'order': 'name'},
        rents: rent(
          menu: [
            ['water', 'sort'],
            ['clear', 'dig'],
          ],
        ),
      ),
      Ui.page(
        'empty',
        label: 'Empty',
        rents: rent(menuGlobal: const []),
      ),
    ],
  );

  @override
  Map<String, PlaceBuilder> get views => {'list': (_, _) => const SizedBox()};

  @override
  Map<String, ShellAction> get actions => {
    'about': const ShellAction(icon: 'circleHelp', label: 'About', run: _note),
    'water': ShellAction(
      icon: 'sparkles',
      label: 'Water all',
      blockedBy: (_) => 'It rains',
      run: _note,
    ),
    'sort': const ShellAction(
      icon: 'check',
      label: 'Sort',
      children: ['byName', 'byDate'],
    ),
    'byName': ShellAction(
      icon: 'x',
      label: 'By name',
      isActive: (_) => true,
      run: _note,
    ),
    'byDate': const ShellAction(icon: 'x', label: 'By date', run: _note),
    'clear': const ShellAction(
      icon: 'x',
      label: 'Clear',
      confirmation: 'Clear the list?',
      run: _note,
    ),
    'dig': const ShellAction(
      icon: 'x',
      label: 'Dig out',
      isDestructive: true,
      run: _note,
    ),
  };

  static void _note(ActionContext c) => _ran.add(c.place.path);
}

/// The places the actions were run at
final _ran = <String>[];

void main() {
  setUp(_ran.clear);

  Finder button() =>
      find.byWidgetPredicate((e) => e is ShellTarget && e.label == 'Menu');
  Finder menu() => find.byType(ShellMenu);
  Color? colorOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  Future<ShellRuntime> open(WidgetTester tester) async {
    final runtime = await show(tester, module: const _Plants(), at: '/list');
    await tester.tapAndSettle(button());
    return runtime;
  }

  group('ShellMenuButton', () {
    testShell('opens the groups of the place, the shared ones last', (
      tester,
    ) async {
      await open(tester);
      expect(
        tester
            .widget<ShellMenu>(menu())
            .groups
            .map((group) => [for (final entry in group) entry['label']]),
        [
          ['Water all', 'Sort'],
          ['Clear', 'Dig out'],
          ['About'],
        ],
      );
      expect(
        tester.getRect(menu()).right,
        lessThanOrEqualTo(tester.getRect(button()).right),
      );

      await tester.tapAndSettle(button());
      expect(menu(), findsNothing);
    });

    testShell('is not there where no place offers a menu', (tester) async {
      final runtime = await open(tester);
      runtime.shell.navigate('/');
      await tester.pumpAndSettle();
      expect(button(), findsOneWidget);
      runtime.shell.navigate('/empty');
      await tester.pumpAndSettle();
      expect(button(), findsNothing);
    });
  });

  group('ShellMenu', () {
    testShell('runs an action at the place that offers it, and closes', (
      tester,
    ) async {
      await open(tester);
      await tester.tapAndSettle(find.text('About'));
      expect(_ran, ['/']);
      expect(menu(), findsNothing);

      await tester.tapAndSettle(button());
      await tester.tapAndSettle(find.text('Dig out'));
      expect(_ran, ['/', '/list']);
    });

    testShell('says why an action is not possible', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Water all')),
        isSemantics(
          label: 'Water all',
          value: 'It rains',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      await tester.tapAndSettle(find.text('Water all'));
      expect(_ran, isEmpty);
      expect(menu(), findsOneWidget);
      semantics.dispose();
    });

    testShell('shows the children of an action below it', (tester) async {
      await open(tester);
      expect(find.text('By name'), findsNothing);
      await tester.tapAndSettle(find.text('Sort'));
      final entry = find.ancestor(
        of: find.text('By name'),
        matching: find.byType(Row),
      );
      expect(
        find.descendant(of: entry.first, matching: find.shellIcon('check')),
        findsOneWidget,
      );
      await tester.tapAndSettle(find.text('Sort'));
      expect(find.text('By name'), findsNothing);

      await tester.tapAndSettle(find.text('Sort'));
      await tester.tapAndSettle(find.text('By date'));
      expect(_ran, ['/list']);
      expect(menu(), findsNothing);
    });

    testShell('marks what destroys something, and asks if it has to', (
      tester,
    ) async {
      await open(tester);
      final danger = tester.element(menu()).shellTheme.colors.danger;
      expect(colorOf(tester, 'Clear'), danger);
      expect(colorOf(tester, 'Dig out'), danger);
      expect(colorOf(tester, 'Sort'), isNot(danger));

      await tester.tapAndSettle(find.text('Clear'));
      expect(menu(), findsNothing);
      expect(find.text('Clear the list?'), findsOneWidget);
      expect(_ran, isEmpty);
      await tester.tapAndSettle(find.text('Yes'));
      expect(_ran, ['/list']);
    });
  });
}
