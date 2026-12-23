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

import 'controls.dart';
import 'shell_theme.dart';

// #############################################################################
/// The question of a place and its elements, in the middle of the page
class ElementPage extends StatelessWidget {
  /// Constructor
  /// - [below] Shown below the elements
  const ElementPage(this.place, {super.key, this.below = const []});

  /// The place
  final Tree<Json> place;

  /// Shown below the elements
  final List<Widget> below;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final question = place.data[UiKey.question];
    final hasElements = ShellReader.elementsOf(place).isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        // A touch next to the controls goes to what shows through
        hitTestBehavior: UiNode(place).showsBehind
            ? HitTestBehavior.deferToChild
            : HitTestBehavior.opaque,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 28).clamp(0, double.infinity),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (question != null) ...[
                    Text(
                      context.text(question),
                      style: context.shellTheme.question,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (hasElements) ElementList(place: place),
                  for (final widget in below) ...[
                    const SizedBox(height: 10),
                    widget,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// Opens a place. Looks and texts come from the UI tree.
class PlaceTile extends StatelessWidget {
  /// Constructor
  /// - [place] The place that is opened
  /// - [isRow] Is the tile a row on a card?
  /// - [summary] Replaces the summary of the place
  const PlaceTile(this.place, {super.key, this.isRow = false, this.summary});

  /// The place that is opened
  final Tree<Json> place;

  /// Is the tile a row on a card?
  final bool isRow;

  /// Replaces the summary of the place
  final String? summary;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final tile = (place.data[UiKey.tile] as Json?) ?? const {};
    final text = summary ?? context.text(tile[UiKey.summary]);

    return HelpTarget(
      node: place,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.runtime.shell.navigate(place.path),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: isRow
                ? null
                : BoxDecoration(
                    color: context.shellTheme.colors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.shellTheme.colors.border),
                  ),
            child: Row(
              children: [
                if (tile[UiKey.icon] case final String icon) ...[
                  ShellIcon(
                    icon,
                    color:
                        colorOf(tile[UiKey.color]) ??
                        context.shellTheme.colors.accent,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TreeBuilder<Object?>(
                        read: () => UiNode(place).label,
                        builder: (context, label) => Text(
                          context.text(label),
                          style: context.shellTheme.row.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (text.isNotEmpty)
                        Text(
                          text,
                          style: context.shellTheme.small,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                ShellIcon(
                  'chevronRight',
                  size: 16,
                  color: context.shellTheme.colors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// Tiles in two columns filling the available space
class TileGrid extends StatelessWidget {
  /// Constructor
  /// - [rows] The number of rows that fit without scrolling
  const TileGrid({super.key, required this.tiles, this.rows = 4});

  /// The tiles
  final List<Widget> tiles;

  /// The number of rows that fit without scrolling
  final int rows;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 6.0;
      final height = (constraints.maxHeight - gap * (rows - 1)) / rows;
      return GridView.count(
        padding: EdgeInsets.zero,
        crossAxisCount: 2,
        mainAxisSpacing: gap,
        crossAxisSpacing: gap,
        childAspectRatio:
            (constraints.maxWidth - gap) / 2 / height.clamp(52, 120),
        children: tiles,
      );
    },
  );
}
