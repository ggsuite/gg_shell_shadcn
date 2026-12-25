// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:gg_shell_test/gg_shell_test.dart';

import 'garden.dart';

void main() {
  testShell('ElementPage shows the question of a place', (tester) async {
    await show(tester, at: '/setup');
    expect(find.text('Which bed?'), findsOneWidget);
  });

  testShell('PlaceTile opens a place', (tester) async {
    final runtime = await show(tester);
    expect(find.text('What grows'), findsOneWidget);
    await tester.tapAndSettle(find.text('Beds'));
    expect('${runtime.shell.navigation.uri}', '/beds');
  });

  testShell('PlaceTile can be a row without a border', (tester) async {
    final runtime = await show(tester);
    runtime.views['start'] = (_, place) =>
        PlaceTile(place.childByPath('/beds/rose'), isRow: true);
    runtime.shell.navigate('/beds');
    await tester.pumpAndSettle();
    runtime.shell.navigate('/');
    await tester.pumpAndSettle();
    expect(find.text('Rose'), findsOneWidget);
    expect(find.shellIcon('chevronRight'), findsOneWidget);

    // Without a color of its own the icon has the one of the shell
    final color = tester.widget<ShellIcon>(find.shellIcon('x')).color;
    expect(color, const ShellColors().accent);
  });
}
