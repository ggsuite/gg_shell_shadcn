// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'controls.dart';
import 'place_tiles.dart';
import 'shell_icons.dart';
import 'shell_screen.dart';
import 'shell_theme.dart';
import 'step_tiles.dart';

// #############################################################################
/// The look with the widgets of `shadcn_ui` and Lucide icons: corner buttons,
/// header, pages and footer.
///
/// Extend it to replace a part, e.g. `buildFrame` for a frame of your own.
class ShadcnLook extends ShellLook {
  /// Constructor
  /// - [theme] The colors and the type. By default they are dark.
  const ShadcnLook({this.theme = const ShadcnShellTheme()});

  /// The colors and the type
  final ShadcnShellTheme theme;

  // ...........................................................................
  @override
  Widget buildApp(BuildContext context, ShellRouting routing) {
    final data = theme.shadcn;
    return ShadApp.router(
      title: routing.title,
      themeMode: theme.colors.brightness == Brightness.light
          ? ThemeMode.light
          : ThemeMode.dark,
      theme: data,
      darkTheme: data,
      routerDelegate: routing.delegate,
      routeInformationParser: routing.parser,
    );
  }

  // ...........................................................................
  @override
  Widget buildTheme(BuildContext context, Widget child) {
    final data = theme.shadcn;
    return ShellThemeScope(
      theme: theme,
      child: ShadTheme(
        data: data,
        // An app around the shell may have no style for its texts
        child: DefaultTextStyle(
          style: data.textTheme.p.copyWith(color: theme.colors.text),
          child: child,
        ),
      ),
    );
  }

  // ...........................................................................
  @override
  Widget buildFrame(BuildContext context, Widget pages) =>
      ShellScreen(pages: pages);

  // ...........................................................................
  @override
  Widget buildPlace(BuildContext context, Tree<Json> place) =>
      ElementPage(place);

  // ...........................................................................
  @override
  Widget buildSteps(BuildContext context, List<ShellStep> steps) =>
      StepTiles(steps);

  // ...........................................................................
  @override
  Color backgroundOf(BuildContext context) => theme.colors.background;

  // ...........................................................................
  @override
  Map<String, ControlBuilder> get controls => const {
    UiControl.label: buildLabel,
    UiControl.toggle: buildToggle,
    UiControl.choice: buildChoice,
    UiControl.number: buildNumber,
    UiControl.text: buildTextField,
    UiControl.trigger: buildTrigger,
  };

  // ...........................................................................
  @override
  Map<String, ShellIconBuilder> get icons => shellIcons;
}
