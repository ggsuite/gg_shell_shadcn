// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';

void main() {
  const theme = ShadcnShellTheme();

  group('ShadcnShellTheme', () {
    test('is dark by default, and light with light colors', () {
      expect(theme.shadcn.brightness, Brightness.dark);
      const light = ShellColors(
        background: Color(0xFFFFFFFF),
        text: Color(0xFF000000),
      );
      expect(
        const ShadcnShellTheme(colors: light).shadcn.brightness,
        Brightness.light,
      );
    });

    test('gives a style for every kind of text', () {
      for (final (style, size) in [
        (theme.title, 16),
        (theme.small, 12),
        (theme.help, 11.5),
        (theme.row, 14),
        (theme.question, 15),
        (theme.section, 12),
      ]) {
        expect(style.fontSize, size);
        expect(style.fontFamily, 'packages/shadcn_ui/Geist');
      }
      expect(theme.small.color, theme.colors.muted);
    });

    test('equals a theme with the same values', () {
      // Not const, so that they are different objects
      ShadcnShellTheme create({double size = 9, int accent = 1}) =>
          ShadcnShellTheme(
            colors: ShellColors(accent: Color(accent)),
            type: ShellType(title: ShellFont(size: size)),
          );
      expect(create(), create());
      expect(create().hashCode, create().hashCode);
      expect(create(size: 10), isNot(create()));
      expect(create(accent: 2), isNot(create()));
      expect(create(), isNot(theme));
    });

    testWidgets('comes from the context, or is the default', (tester) async {
      late ShadcnShellTheme found;
      final reader = Builder(
        builder: (context) {
          found = context.shellTheme;
          return const SizedBox();
        },
      );
      await tester.pumpWidget(reader);
      expect(found, theme);

      const other = ShadcnShellTheme(type: ShellType(family: 'Serif'));
      await tester.pumpWidget(ShellThemeScope(theme: theme, child: reader));
      await tester.pumpWidget(ShellThemeScope(theme: other, child: reader));
      expect(found, other);
    });
  });

  test('colorOf(hex) reads a color', () {
    expect(colorOf('c4a7f7'), const Color(0xFFC4A7F7));
    expect(colorOf(null), isNull);
  });
}
