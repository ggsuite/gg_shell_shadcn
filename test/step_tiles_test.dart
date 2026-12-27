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
  group('StepTiles', () {
    testShell('shows the steps of a workflow in two columns', (tester) async {
      final runtime = await show(tester, at: '/setup/b?setup-steps=all');
      expect(find.byType(StepTiles), findsOneWidget);
      expect(find.text('0 OF 3 DONE'), findsOneWidget);

      Offset at(String label) => tester.getTopLeft(find.text(label));
      expect(at('Second').dx, at('First').dx);
      expect(at('Second').dy, greaterThan(at('First').dy));
      expect(at('Third').dx, greaterThan(at('First').dx));
      expect(at('Third').dy, at('First').dy);

      // The user has never been at the first one
      await tester.tapAndSettle(find.text('First'));
      expect('${runtime.shell.navigation.uri}', '/setup/a');
      expect(find.byType(StepTiles), findsNothing);
    });

    testShell('shows how each one stands, and scrolls to the current one', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final opened = <int>[];
      final runtime = await show(tester);
      runtime.views['start'] = (context, _) =>
          context.look.buildSteps(context, [
            for (var i = 0; i < 48; i++)
              ShellStep(
                label: 'File $i',
                summary: i == 20 ? 'loud' : null,
                status: switch (i) {
                  < 18 => StepStatus.done,
                  19 => StepStatus.problem,
                  20 => StepStatus.current,
                  _ => StepStatus.pending,
                },
                lockedBy: i == 21 ? 'Listen first' : null,
                onOpen: () => opened.add(i),
              ),
          ]);
      runtime.shell.navigate('/beds');
      await tester.pumpAndSettle();
      runtime.shell.navigate('/');
      await tester.pumpAndSettle();
      expect(find.text('18 OF 48 DONE'), findsOneWidget);
      expect(find.text('File 20').hitTestable(), findsOneWidget);
      expect(find.text('loud'), findsOneWidget);
      expect(find.shellIcon('lock'), findsOneWidget);

      await tester.tapAndSettle(find.text('File 21'));
      expect(opened, isEmpty);
      expect(find.text('Listen first'), findsOneWidget);
      await tester.tapAndSettle(find.text('File 19'));
      await tester.tapAndSettle(find.text('File 19'));
      expect(opened, contains(19));

      // A screen reader goes down one column after the other
      final read = [
        for (final node in find.semantics.byLabel(RegExp('^File')).evaluate())
          node.label,
      ];
      expect(read.first, 'File 0');
      final order = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((e) => e.label)
          .where((e) => e.startsWith('File'))
          .toList();
      expect(order.indexOf('File 21'), order.indexOf('File 20') + 1);
      semantics.dispose();
    });

    testShell('has one column where there is no room for two', (tester) async {
      await show(tester, at: '/setup?setup-steps=all');
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      final first = tester.getTopLeft(find.text('First'));
      expect(tester.getTopLeft(find.text('Third')).dx, first.dx);
    });
  });
}
