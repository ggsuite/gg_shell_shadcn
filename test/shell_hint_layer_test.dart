// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';

void main() {
  late ShellHints hints;

  /// A screen of 400 x 300 with a small widget on it and the layer over it
  Future<Rect> showHintAt(WidgetTester tester, Offset position) async {
    tester.view
      ..physicalSize = const Size(400, 300)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final target = GlobalKey();
    hints = ShellHints();
    addTearDown(hints.dispose);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned(
              left: position.dx,
              top: position.dy,
              child: SizedBox(key: target, width: 40, height: 30),
            ),
            Positioned.fill(child: ShellHintLayer(hints: hints)),
          ],
        ),
      ),
    );

    hints.toggle(
      ShellHint(text: 'A hint with some words', target: target.currentContext!),
    );
    await tester.pump();
    return tester.getRect(find.byKey(target));
  }

  Rect arrowOf(WidgetTester tester) =>
      tester.getRect(find.byKey(ShellHintLayer.arrowKey));

  Rect textOf(WidgetTester tester) =>
      tester.getRect(find.text('A hint with some words'));

  group('ShellHintLayer', () {
    testWidgets('puts the bubble below a widget in the upper half', (
      tester,
    ) async {
      final target = await showHintAt(tester, const Offset(180, 20));
      expect(arrowOf(tester).top, target.bottom);
      expect(arrowOf(tester).center.dx, target.center.dx);
      expect(textOf(tester).top, greaterThan(arrowOf(tester).bottom));
    });

    testWidgets('puts the bubble above a widget in the lower half', (
      tester,
    ) async {
      final target = await showHintAt(tester, const Offset(180, 250));
      expect(arrowOf(tester).bottom, target.top);
      expect(arrowOf(tester).center.dx, target.center.dx);
      expect(textOf(tester).bottom, lessThan(arrowOf(tester).top));
    });

    testWidgets('keeps the bubble on the screen and the arrow at the widget', (
      tester,
    ) async {
      final target = await showHintAt(tester, const Offset(355, 20));
      expect(arrowOf(tester).center.dx, target.center.dx);
      expect(textOf(tester).right, lessThan(400 - 8));
    });

    testWidgets('closes with a tap beside the widget, but not on it', (
      tester,
    ) async {
      final target = await showHintAt(tester, const Offset(180, 20));
      await tester.tapAt(target.center);
      await tester.pump();
      expect(hints.hint, isNotNull);

      await tester.tapAt(const Offset(20, 280));
      await tester.pump();
      expect(hints.hint, isNull);
      expect(find.byKey(ShellHintLayer.arrowKey), findsNothing);
    });
  });

  testWidgets('follows its widget and the colors of the shell', (tester) async {
    final target = GlobalKey();
    final hints = ShellHints();
    addTearDown(hints.dispose);

    Future<void> showAt(double top, Color color) async {
      await tester.pumpWidget(
        ShellThemeScope(
          theme: ShadcnShellTheme(colors: ShellColors(hint: color)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(
              children: [
                Positioned(
                  left: 100,
                  top: top,
                  child: SizedBox(key: target, width: 40, height: 30),
                ),
                Positioned.fill(child: ShellHintLayer(hints: hints)),
              ],
            ),
          ),
        ),
      );
    }

    await showAt(20, const Color(0xFF111111));
    final hint = ShellHint(text: 'Hint', target: target.currentContext!);
    hints.toggle(hint);
    await tester.pump();
    final before = arrowOf(tester).top;

    await showAt(60, const Color(0xFF222222));
    hints
      ..close()
      ..toggle(hint);
    await tester.pump();
    expect(arrowOf(tester).top, before + 40);
  });

  testWidgets('shows nothing for a widget that is gone', (tester) async {
    await showHintAt(tester, const Offset(180, 20));
    final hint = hints.hint!;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ShellHintLayer(hints: hints),
      ),
    );
    hints
      ..close()
      ..toggle(hint);
    await tester.pump();
    expect(find.byKey(ShellHintLayer.arrowKey), findsNothing);
  });
}
