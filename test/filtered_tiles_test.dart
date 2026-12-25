// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:gg_shell_test/gg_shell_test.dart';

import 'garden.dart';

void main() {
  testShell('FilteredTiles follows the search, in a grid', (tester) async {
    final runtime = await show(tester);
    runtime.views['start'] = (_, place) => FilteredTiles(
      title: 'All places',
      places: () => place.children.where((e) => UiNode(e).isPage),
      summaryOf: (place) => 'About ${place.key}',
    );
    runtime.shell.navigate('/beds');
    await tester.pumpAndSettle();
    runtime.shell.navigate('/');
    await tester.pumpAndSettle();
    expect(find.text('ALL PLACES'), findsOneWidget);
    expect(find.byType(TileGrid), findsOneWidget);
    expect(find.text('About beds'), findsOneWidget);

    runtime.query.value = 'nothing like that';
    await tester.pumpAndSettle();
    expect(find.text('About beds'), findsNothing);
    runtime.query.value = '';
    await tester.pumpAndSettle();
  });
}
