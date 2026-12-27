// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';

import 'shell_theme.dart';

// #############################################################################
/// All steps of a workflow, or of whatever else the user goes through, in two
/// columns: the first half on the left, the second one on the right.
///
/// It says how many are done, and starts with the current one in sight. A tap
/// opens a step. One that is locked says what is missing.
class StepTiles extends StatefulWidget {
  /// Constructor
  const StepTiles(this.steps, {super.key});

  /// The steps
  final List<ShellStep> steps;

  /// Below this width the columns lie below each other
  static const minWidth = 420.0;

  /// The space between two tiles
  static const gap = 6.0;

  @override
  State<StepTiles> createState() => _StepTilesState();
}

// #############################################################################
class _StepTilesState extends State<StepTiles> {
  final _current = GlobalKey();

  // ...........................................................................
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showCurrent());
  }

  // ...........................................................................
  void _showCurrent() {
    final tile = _current.currentContext;
    if (tile != null) {
      Scrollable.ensureVisible(tile, alignment: 0.5);
    }
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _countOfDone(context).toUpperCase(),
                  style: context.shellTheme.section,
                ),
              ),
              _buildColumns(
                count: constraints.maxWidth < StepTiles.minWidth ? 1 : 2,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  // ...........................................................................
  Widget _buildColumns({required int count}) {
    final steps = widget.steps;
    final rows = (steps.length / count).ceil();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var column = 0; column < count; column++) ...[
          if (column > 0) const SizedBox(width: StepTiles.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (
                  var i = column * rows;
                  i < math.min((column + 1) * rows, steps.length);
                  i++
                )
                  _buildTile(i),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ...........................................................................
  Widget _buildTile(int index) {
    final step = widget.steps[index];
    return Padding(
      key: step.status == StepStatus.current ? _current : ValueKey(index),
      padding: const EdgeInsets.only(bottom: StepTiles.gap),
      // A screen reader goes down the left column before the right one
      child: Semantics(
        sortKey: OrdinalSortKey(index.toDouble()),
        child: ShellStepTarget(step: step, child: _Tile(step)),
      ),
    );
  }

  // ...........................................................................
  String _countOfDone(BuildContext context) {
    final done = widget.steps.where((e) => e.status == StepStatus.done);
    return context.text(
      context.runtime.shell.texts.filled(ShellText.stepsDone, {
        'done': '${done.length}',
        'count': '${widget.steps.length}',
      }),
    );
  }
}

// #############################################################################
class _Tile extends StatelessWidget {
  const _Tile(this.step);

  final ShellStep step;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final theme = context.shellTheme;
    final isCurrent = step.status == StepStatus.current;
    final summary = step.summary;

    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCurrent ? theme.colors.accent : theme.colors.border,
        ),
      ),
      child: Row(
        children: [
          SizedBox.square(dimension: 16, child: Center(child: _sign(context))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.label,
                  style: step.isLocked
                      ? theme.row.copyWith(color: theme.colors.muted)
                      : theme.row,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (summary != null)
                  Text(
                    summary,
                    style: theme.small,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ...........................................................................
  Widget _sign(BuildContext context) {
    final colors = context.shellTheme.colors;
    if (step.isLocked) {
      return ShellIcon('lock', size: 14, color: colors.muted);
    }
    return switch (step.status) {
      StepStatus.done => ShellIcon('check', size: 16, color: colors.done),
      StepStatus.current => ShellStepDot(colors.accent),
      StepStatus.problem => ShellStepDot(colors.danger),
      StepStatus.pending => ShellStepDot(colors.pending),
    };
  }
}

// #############################################################################
/// A dot standing for a step
class ShellStepDot extends StatelessWidget {
  /// Constructor
  const ShellStepDot(this.color, {super.key});

  /// Says how the step stands
  final Color color;

  /// The width and the height
  static const size = 9.0;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}
