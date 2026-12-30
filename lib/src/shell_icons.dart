// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

// .............................................................................
/// An icon from a font, e.g. one of `LucideIcons`.
///
/// Flutter leaves out icons that are not named in the code. So name it where
/// you register it.
ShellIconBuilder fontIcon(IconData icon) =>
    (context, size, color) => Icon(icon, size: size, color: color);

// .............................................................................
/// An icon from an SVG file in the assets
/// - [package] The package the file belongs to. By default the app.
/// - [isColored] Does it keep its own colors?
ShellIconBuilder svgIcon(
  String asset, {
  String? package,
  bool isColored = false,
}) =>
    (context, size, color) => SvgPicture.asset(
      asset,
      package: package,
      width: size,
      height: size,
      colorFilter: isColored || color == null
          ? null
          : ColorFilter.mode(color, BlendMode.srcIn),
    );

// .............................................................................
/// One or two characters instead of an icon, e.g. `½`
ShellIconBuilder textIcon(String text) =>
    (context, size, color) => Text(
      text,
      style: TextStyle(
        fontSize: size * 0.65,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );

// .............................................................................
/// The icons the shell itself needs. Apps bring their own ones.
final Map<String, ShellIconBuilder> shellIcons = {
  'arrowLeft': fontIcon(LucideIcons.arrowLeft),
  'arrowRight': fontIcon(LucideIcons.arrowRight),
  'bot': fontIcon(LucideIcons.bot),
  'check': fontIcon(LucideIcons.check),
  'chevronLeft': fontIcon(LucideIcons.chevronLeft),
  'chevronRight': fontIcon(LucideIcons.chevronRight),
  'circleHelp': fontIcon(LucideIcons.circleHelp),
  'ellipsisVertical': fontIcon(LucideIcons.ellipsisVertical),
  'lock': fontIcon(LucideIcons.lock),
  'redo2': fontIcon(LucideIcons.redo2),
  'search': fontIcon(LucideIcons.search),
  'sparkles': fontIcon(LucideIcons.sparkles),
  'undo2': fontIcon(LucideIcons.undo2),
  'x': fontIcon(LucideIcons.x),
};
