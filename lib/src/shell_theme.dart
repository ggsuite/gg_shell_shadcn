// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

// #############################################################################
/// The colors of the shell. By default they are dark.
@immutable
class ShellColors {
  /// Constructor
  const ShellColors({
    this.background = const Color(0xFF0B0C11),
    this.card = const Color(0xFF161920),
    this.raised = const Color(0xFF2B2F3B),
    this.border = const Color(0xFF2B2F3B),
    this.line = const Color(0xFF3B3E48),
    this.text = const Color(0xFFFAFAFA),
    this.muted = const Color(0xFF9499A8),
    this.accent = const Color(0xFFC4A7F7),
    this.ear = const Color(0xFFE4E4E7),
    this.danger = const Color(0xFFF87171),
    this.done = const Color(0xFF86EFAC),
    this.pending = const Color(0xFF525869),
    this.hint = const Color(0xFF222632),
    this.hintBorder = const Color(0xFF4A4F5D),
  });

  /// The color behind the pages
  final Color background;

  /// Cards, tiles and buttons
  final Color card;

  /// What stands out from a card, e.g. a chosen option
  final Color raised;

  /// The borders of cards
  final Color border;

  /// The lines of the frame
  final Color line;

  /// Texts
  final Color text;

  /// Texts that step back
  final Color muted;

  /// What shall be noticed
  final Color accent;

  /// The corner buttons
  final Color ear;

  /// What destroys something or is wrong
  final Color danger;

  /// What is finished
  final Color done;

  /// What is still to come
  final Color pending;

  /// The speech bubble of a hint. It lies over cards and stands out from them.
  final Color hint;

  /// The border of that bubble
  final Color hintBorder;

  // ...........................................................................
  /// Are the texts darker than the background, or lighter?
  Brightness get brightness =>
      background.computeLuminance() > text.computeLuminance()
      ? Brightness.light
      : Brightness.dark;

  // ...........................................................................
  @override
  bool operator ==(Object other) =>
      other is ShellColors &&
      _all.indexed.every((e) => e.$2 == other._all[e.$1]);

  @override
  int get hashCode => Object.hashAll(_all);

  // ...........................................................................
  List<Color> get _all => [
    background,
    card,
    raised,
    border,
    line,
    text,
    muted,
    accent,
    ear,
    danger,
    done,
    pending,
    hint,
    hintBorder,
  ];
}

// #############################################################################
/// How large and how bold a text is
@immutable
class ShellFont {
  /// Constructor
  const ShellFont({
    required this.size,
    this.weight = FontWeight.w400,
    this.height,
    this.letterSpacing,
  });

  /// The size of the text
  final double size;

  /// How bold it is
  final FontWeight weight;

  /// The height of a line, as a multiple of [size]
  final double? height;

  /// The space between two letters
  final double? letterSpacing;

  // ...........................................................................
  @override
  bool operator ==(Object other) =>
      other is ShellFont &&
      size == other.size &&
      weight == other.weight &&
      height == other.height &&
      letterSpacing == other.letterSpacing;

  @override
  int get hashCode => Object.hash(size, weight, height, letterSpacing);
}

// #############################################################################
/// The type of the shell
@immutable
class ShellType {
  /// Constructor
  const ShellType({
    this.family = 'packages/shadcn_ui/Geist',
    this.title = const ShellFont(
      size: 16,
      height: 1.25,
      weight: FontWeight.w600,
    ),
    this.small = const ShellFont(size: 12, height: 1.34),
    this.help = const ShellFont(size: 11.5, height: 1.34),
    this.row = const ShellFont(size: 14, height: 1.3, weight: FontWeight.w500),
    this.question = const ShellFont(size: 15, weight: FontWeight.w600),
    this.section = const ShellFont(
      size: 12,
      letterSpacing: 0.72,
      weight: FontWeight.w500,
    ),
  });

  /// The font family. For a font of a package it starts with
  /// `packages/<name>/`.
  final String family;

  /// The title in the header
  final ShellFont title;

  /// Explanations and other texts that step back
  final ShellFont small;

  /// The help text in the footer
  final ShellFont help;

  /// The name of a control or a tile
  final ShellFont row;

  /// The question of a place
  final ShellFont question;

  /// The title of a section on a page
  final ShellFont section;

  // ...........................................................................
  @override
  bool operator ==(Object other) =>
      other is ShellType &&
      family == other.family &&
      title == other.title &&
      small == other.small &&
      help == other.help &&
      row == other.row &&
      question == other.question &&
      section == other.section;

  @override
  int get hashCode =>
      Object.hash(family, title, small, help, row, question, section);
}

// #############################################################################
/// The theme of the shell: its colors and its type.
///
/// What is not given stays as it is. The theme of `shadcn_ui` is derived from
/// it. Read it with `context.shellTheme`.
@immutable
class ShadcnShellTheme {
  /// Constructor
  const ShadcnShellTheme({
    this.colors = const ShellColors(),
    this.type = const ShellType(),
  });

  /// The colors
  final ShellColors colors;

  /// The type
  final ShellType type;

  // ...........................................................................
  /// The theme around [context]
  static ShadcnShellTheme of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellThemeScope>()?.theme ??
      const ShadcnShellTheme();

  // ######################
  // Text styles
  // ######################

  /// The title in the header
  TextStyle get title => _style(type.title, colors.text);

  /// Explanations and other texts that step back
  TextStyle get small => _style(type.small, colors.muted);

  /// The help text in the footer
  TextStyle get help => _style(type.help, colors.muted);

  /// The name of a control or a tile
  TextStyle get row => _style(type.row, colors.text);

  /// The question of a place
  TextStyle get question => _style(type.question, colors.text);

  /// The title of a section on a page
  TextStyle get section => _style(type.section, colors.muted);

  // ...........................................................................
  /// The theme of the widgets of `shadcn_ui`
  ShadThemeData get shadcn {
    final brightness = colors.brightness;
    final base = brightness == Brightness.light
        ? const ShadZincColorScheme.light()
        : const ShadZincColorScheme.dark();

    return ShadThemeData(
      brightness: brightness,
      radius: BorderRadius.circular(8),
      textTheme: ShadTextTheme(family: type.family),
      colorScheme: base.copyWith(
        background: colors.background,
        foreground: colors.text,
        card: colors.card,
        cardForeground: colors.text,
        popover: colors.card,
        popoverForeground: colors.text,
        primary: colors.text,
        primaryForeground: colors.background,
        secondary: colors.raised,
        secondaryForeground: colors.text,
        muted: colors.raised,
        mutedForeground: colors.muted,
        accent: colors.raised,
        accentForeground: colors.text,
        destructive: colors.danger,
        border: colors.border,
        input: colors.border,
        ring: colors.accent,
      ),
    );
  }

  // ...........................................................................
  @override
  bool operator ==(Object other) =>
      other is ShadcnShellTheme && colors == other.colors && type == other.type;

  @override
  int get hashCode => Object.hash(colors, type);

  // ...........................................................................
  TextStyle _style(ShellFont font, Color color) => TextStyle(
    fontFamily: type.family,
    fontSize: font.size,
    height: font.height,
    letterSpacing: font.letterSpacing,
    fontWeight: font.weight == FontWeight.w400 ? null : font.weight,
    color: color,
  );
}

// #############################################################################
/// Hands a theme over to the widgets below
class ShellThemeScope extends InheritedWidget {
  /// Constructor
  const ShellThemeScope({super.key, required this.theme, required super.child});

  /// The theme
  final ShadcnShellTheme theme;

  @override
  bool updateShouldNotify(ShellThemeScope oldWidget) =>
      theme != oldWidget.theme;
}

// #############################################################################
/// A shortcut to the theme
extension ShellThemeContext on BuildContext {
  /// The theme of the shell
  ShadcnShellTheme get shellTheme => ShadcnShellTheme.of(this);
}

// .............................................................................
/// Reads a color written as hex value, e.g. `c4a7f7`. Null if there is none.
Color? colorOf(Object? hex) =>
    hex is String ? Color(0xFF000000 | int.parse(hex, radix: 16)) : null;
