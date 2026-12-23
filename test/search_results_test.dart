// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';

import 'garden.dart';

void main() {
  Future<ShellRuntime> search(WidgetTester tester, String query) async {
    final runtime = await show(tester, languages: ['en', 'de']);
    await tap(tester, icon('search'));
    await tester.enterText(find.byType(EditableText), query);
    await tester.pumpAndSettle();
    return runtime;
  }

  group('TreeSearchResults', () {
    testShell('says when there is nothing', (tester) async {
      await search(tester, 'elephant');
      expect(
        find.text(pickText(ShellText.nothingFound.shipped, ['en'])),
        findsOneWidget,
      );
    });

    testShell('finds an element in another language and opens it', (
      tester,
    ) async {
      final runtime = await search(tester, 'wasser');
      expect(find.text('de: Wasser'), findsOneWidget);
      expect(find.text('Garden › Beds'), findsOneWidget);
      await tap(tester, find.text('Water'));
      expect('${runtime.shell.navigation.uri}', '/beds');
      expect(runtime.shell.isSearching, isFalse);
      expect(runtime.shell.focused?.key, 'water');
    });

    testShell('opens a place without a help', (tester) async {
      final runtime = await search(tester, 'rose');
      await tap(tester, find.text('Rose'));
      expect('${runtime.shell.navigation.uri}', '/beds/rose');
      expect(runtime.shell.focused, isNull);
    });
  });
}
