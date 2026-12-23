// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gg_shell/gg_shell.dart';

import 'shell_theme.dart';

// #############################################################################
/// Shows the hint of [hints] in a speech bubble. The arrow of the bubble
/// points at the widget the hint belongs to.
///
/// It fills the screen of the shell, so the bubble never leaves it.
class ShellHintLayer extends StatefulWidget {
  /// Constructor
  const ShellHintLayer({super.key, required this.hints});

  /// The hint to be shown
  final ShellHints hints;

  /// The key of the arrow, for tests
  static const arrowKey = ValueKey('shellHintArrow');

  @override
  State<ShellHintLayer> createState() => _ShellHintLayerState();
}

// #############################################################################
class _ShellHintLayerState extends State<ShellHintLayer> {
  // ...........................................................................
  /// Where the widget of a hint lies within this layer
  Rect? _targetOf(ShellHint hint) {
    final layer = context.findRenderObject();
    final target = hint.target.mounted ? hint.target.findRenderObject() : null;
    if (layer is! RenderBox || target is! RenderBox || !target.attached) {
      return null;
    }

    final origin = target.localToGlobal(Offset.zero, ancestor: layer);
    final opposite = target.localToGlobal(
      target.size.bottomRight(Offset.zero),
      ancestor: layer,
    );
    return hint.inset.deflateRect(Rect.fromPoints(origin, opposite));
  }

  // ...........................................................................
  /// A tap anywhere closes the hint. A tap on its own widget is left to that
  /// widget, which closes it as well.
  void _onPointerDown(PointerDownEvent event, Rect target) {
    if (!target.contains(event.localPosition)) {
      widget.hints.close();
    }
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.hints,
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) {
        final hint = widget.hints.hint;
        final target = hint == null ? null : _targetOf(hint);
        if (hint == null || target == null) {
          return const SizedBox.expand();
        }

        // The bubble goes to the side that has more room
        final isBelow = target.center.dy < constraints.maxHeight / 2;

        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) => _onPointerDown(event, target),
          child: CustomMultiChildLayout(
            delegate: _BubbleLayout(target: target, isBelow: isBelow),
            children: [
              LayoutId(
                id: _Part.body,
                child: Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: context.shellTheme.colors.hint,
                      borderRadius: BorderRadius.circular(_BubbleLayout.radius),
                      border: Border.all(
                        color: context.shellTheme.colors.hintBorder,
                      ),
                    ),
                    child: Text(hint.text, style: context.shellTheme.row),
                  ),
                ),
              ),
              LayoutId(
                id: _Part.arrow,
                child: CustomPaint(
                  key: ShellHintLayer.arrowKey,
                  painter: _ArrowPainter(
                    pointsUp: isBelow,
                    color: context.shellTheme.colors.hint,
                    borderColor: context.shellTheme.colors.hintBorder,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// #############################################################################
enum _Part { body, arrow }

// #############################################################################
/// Puts the bubble next to its target without leaving the screen, and the
/// arrow between them, right at the middle of the target
class _BubbleLayout extends MultiChildLayoutDelegate {
  _BubbleLayout({required this.target, required this.isBelow});

  final Rect target;
  final bool isBelow;

  static const radius = 8.0;
  static const _arrow = Size(14, 7);
  static const _margin = 8.0;
  static const _maxWidth = 280.0;

  // ...........................................................................
  @override
  void performLayout(Size size) {
    final room = math.max(0.0, size.width - 2 * _margin);
    final body = layoutChild(
      _Part.body,
      BoxConstraints(maxWidth: math.min(_maxWidth, room)),
    );
    layoutChild(_Part.arrow, BoxConstraints.tight(_arrow));

    final double left = (target.center.dx - body.width / 2).clamp(
      _margin,
      math.max(_margin, size.width - _margin - body.width),
    );

    // The arrow lies one pixel over the edge of the bubble and hides the
    // border there
    final top = isBelow
        ? target.bottom + _arrow.height - 1
        : target.top - _arrow.height + 1 - body.height;
    final double arrowLeft = (target.center.dx - _arrow.width / 2).clamp(
      left + radius,
      math.max(left + radius, left + body.width - radius - _arrow.width),
    );

    positionChild(_Part.body, Offset(left, top));
    positionChild(
      _Part.arrow,
      Offset(
        arrowLeft,
        isBelow ? top - _arrow.height + 1 : top + body.height - 1,
      ),
    );
  }

  // ...........................................................................
  @override
  bool shouldRelayout(_BubbleLayout oldDelegate) =>
      target != oldDelegate.target || isBelow != oldDelegate.isBelow;
}

// #############################################################################
/// The arrow of the bubble: filled like the bubble, with a border at the two
/// sides that lead to its tip
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({
    required this.pointsUp,
    required this.color,
    required this.borderColor,
  });

  final bool pointsUp;
  final Color color;
  final Color borderColor;

  // ...........................................................................
  @override
  void paint(Canvas canvas, Size size) {
    final base = pointsUp ? size.height : 0.0;
    final tip = pointsUp ? 0.0 : size.height;
    final sides = Path()
      ..moveTo(0, base)
      ..lineTo(size.width / 2, tip)
      ..lineTo(size.width, base);

    canvas
      ..drawPath(Path.from(sides)..close(), Paint()..color = color)
      ..drawPath(
        sides,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = borderColor,
      );
  }

  // ...........................................................................
  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      pointsUp != oldDelegate.pointsUp ||
      color != oldDelegate.color ||
      borderColor != oldDelegate.borderColor;
}
