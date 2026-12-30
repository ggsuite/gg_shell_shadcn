// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'shell_menu.dart';
import 'shell_theme.dart';
import 'step_tiles.dart';

// #############################################################################
/// The header: icon, title and subtitle or the search field, the toolbar and
/// the menu
class ShellHeader extends StatelessWidget {
  /// Constructor
  const ShellHeader({super.key});

  /// The height of the header without the line below
  static const height = 49.0;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Padding(
      padding: const EdgeInsets.only(left: 68, right: 80),
      child: Row(
        children: [
          ShellNodeBuilder<Object?>(
            path: 'slots/icon',
            builder: (context, icon) => icon == null
                ? const SizedBox()
                : Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ShellIcon(
                      icon as String,
                      size: 22,
                      color: context.shellTheme.colors.accent,
                    ),
                  ),
          ),
          Expanded(
            child: ShellNodeBuilder<Object?>(
              path: 'slots/search',
              builder: (context, search) {
                final isOpen = search is Json && search['isOpen'] == true;
                return isOpen
                    ? _SearchField(
                        hint: search['hint'] as String,
                        takesFocus: search['takesFocus'] == true,
                        isPinned: search['isPinned'] == true,
                        count: search['count'] as String?,
                      )
                    : const _Titles();
              },
            ),
          ),
          const _Toolbar(path: 'slots/toolbar'),
          const _Toolbar(path: 'slots/toolbarGlobal', isGlobal: true),
          const ShellMenuButton(),
        ],
      ),
    ),
  );
}

// #############################################################################
class _Titles extends StatelessWidget {
  const _Titles();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ShellNodeBuilder<Object?>(
        path: 'slots/title',
        builder: (context, title) => Text(
          title as String? ?? '',
          style: context.shellTheme.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      ShellNodeBuilder<Object?>(
        path: 'slots/subtitle',
        builder: (context, subtitle) =>
            subtitle is Json ? _Subtitle(subtitle: subtitle) : const SizedBox(),
      ),
    ],
  );
}

// #############################################################################
/// The subtitle. The one of a workflow has a dot for each step, and is a single
/// button as a whole: it opens the page with all steps.
class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.subtitle});

  final Json subtitle;

  /// From one dot to the next
  static const _pitch = 16.0;

  /// What is left for the text at least
  static const _minTextWidth = 60.0;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final steps = (subtitle['steps'] as List?)?.cast<Json>() ?? const [];
    final text = subtitle['text'] as String;
    if (steps.isEmpty) {
      return _buildText(context, text);
    }

    final position = _positionIn(context, steps);
    final spoken = [text, ?position, _countOfDone(context, steps)].join(', ');
    final line = SizedBox(
      // The dots are small, what can be tapped is not
      height: 24,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = steps.length * _pitch + _minTextWidth;
          final hasRoom = width <= constraints.maxWidth;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasRoom) ...[
                for (final step in steps) _buildDot(context, step),
                const SizedBox(width: 3),
              ],
              Flexible(
                child: _buildText(
                  context,
                  hasRoom ? text : [text, ?position].join(' · '),
                ),
              ),
            ],
          );
        },
      ),
    );

    final action = subtitle['action'] as Json?;
    return action == null
        ? Semantics(
            label: spoken,
            child: ExcludeSemantics(child: line),
          )
        : ShellActionTarget(
            action: action,
            value: spoken,
            child: ExcludeSemantics(child: line),
          );
  }

  // ...........................................................................
  Widget _buildText(BuildContext context, String text) => Text(
    text,
    style: context.shellTheme.small,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );

  // ...........................................................................
  Widget _buildDot(BuildContext context, Json step) {
    final colors = context.shellTheme.colors;
    return SizedBox(
      key: ValueKey(step['path']),
      width: _pitch,
      child: Align(
        alignment: Alignment.centerLeft,
        child: ShellStepDot(switch (step['status']) {
          'current' => colors.text,
          'done' => colors.done,
          'problem' => colors.danger,
          _ => colors.pending,
        }),
      ),
    );
  }

  // ...........................................................................
  /// Says at which step the user is. Null while it is none of them.
  static String? _positionIn(BuildContext context, List<Json> steps) {
    final index = steps.indexWhere((e) => e['status'] == 'current');
    return index < 0
        ? null
        : _filled(context, ShellText.stepOf, {
            'step': '${index + 1}',
            'count': '${steps.length}',
          });
  }

  // ...........................................................................
  static String _countOfDone(BuildContext context, List<Json> steps) =>
      _filled(context, ShellText.stepsDone, {
        'done': '${steps.where((e) => e['status'] == 'done').length}',
        'count': '${steps.length}',
      });

  // ...........................................................................
  static String _filled(
    BuildContext context,
    ShellText id,
    Map<String, String> values,
  ) => context.text(context.runtime.shell.texts.filled(id, values));
}

// #############################################################################
/// The search field. What is typed belongs to the place renting the search.
class _SearchField extends StatefulWidget {
  const _SearchField({
    required this.hint,
    required this.takesFocus,
    required this.isPinned,
    required this.count,
  });

  final String hint;

  /// True for a field that stays open. It has a button that clears the text.
  final bool isPinned;

  /// What the place says about the result
  final String? count;

  /// False for a field that is open because its place wants it
  final bool takesFocus;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  TextEditingController? _controller;
  StreamSubscription<String>? _query;

  // ...........................................................................
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final query = context.runtime.query;
    _controller ??= TextEditingController(text: query.value);

    // The text may also come from a link or from outside
    _query ??= query.stream.listen((text) {
      if (_controller!.text != text) {
        _controller!.text = text;
      }
    });
  }

  // ...........................................................................
  @override
  void dispose() {
    _query?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: ShadInput(
      controller: _controller,
      autofocus: widget.takesFocus,
      placeholder: Text(widget.hint),
      onChanged: (text) => context.runtime.query.value = text,
      leading: ShellIcon(
        'search',
        size: 16,
        color: context.shellTheme.colors.muted,
      ),
      trailing: widget.count == null && !widget.isPinned
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.count case final count?)
                  Text(count, style: context.shellTheme.small),
                if (widget.isPinned) _buildClear(context),
              ],
            ),
    ),
  );

  // ...........................................................................
  Widget _buildClear(BuildContext context) {
    final shell = context.runtime.shell;

    // It belongs to the field, so the cursor stays where it is
    return TextFieldTapRegion(
      child: ShellTarget(
        label: context.text(shell.texts[ShellText.clearSearch]),
        onTap: () => shell.isSearching = false,
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: ShellIcon(
            'x',
            size: 16,
            color: context.shellTheme.colors.muted,
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// A section of the toolbar
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.path, this.isGlobal = false});

  final String path;
  final bool isGlobal;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: path,
    builder: (context, actions) {
      final buttons = (actions as List?)?.cast<Json>() ?? const [];
      return Row(
        children: [
          if (isGlobal && buttons.isNotEmpty)
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.only(left: 2, right: 8),
              color: context.shellTheme.colors.line,
            ),
          for (final button in buttons)
            ShellActionTarget(
              key: ValueKey(button['action']),
              action: button,
              child: HeaderButton(
                icon: button['icon'] as String,
                isEnabled: button['isEnabled'] == true,
                isActive: button['isActive'] == true,
              ),
            ),
        ],
      );
    },
  );
}

// #############################################################################
/// A corner button in the shape of an ear
class ShellEar extends StatelessWidget {
  /// Constructor
  /// - [slot] `navLeft` or `navRight`
  const ShellEar({super.key, required this.slot, this.isRight = false});

  /// The slot of the button
  final String slot;

  /// Is it the one at the right?
  final bool isRight;

  /// The size of the button
  static const size = Size(72, 66);

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: 'slots/$slot',
    builder: (context, button) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: button is Json
          ? _buildButton(context, button)
          : const SizedBox.shrink(key: ValueKey('empty')),
    ),
  );

  // ...........................................................................
  Widget _buildButton(BuildContext context, Json button) => SizedBox.fromSize(
    size: size,
    child: ShellActionTarget(
      action: button,
      // The ear is cut out at its lower inner corner
      hintInset: EdgeInsets.only(
        bottom: 16,
        left: isRight ? 16 : 0,
        right: isRight ? 0 : 16,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Transform.flip(
              flipX: isRight,
              child: CustomPaint(
                painter: _EarPainter(context.shellTheme.colors.ear),
              ),
            ),
          ),
          Positioned(
            top: 13,
            left: isRight ? null : 17,
            right: isRight ? 17 : null,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: button['isEnabled'] == true ? 1 : 0.25,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: ShellIcon(
                  button['icon'] as String,
                  key: ValueKey(button['icon']),
                  size: 23,
                  color: context.shellTheme.colors.background,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// #############################################################################
/// Draws the ear at the left
class _EarPainter extends CustomPainter {
  const _EarPainter(this.color);

  final Color color;

  // ...........................................................................
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(72, 0)
      ..cubicTo(61, 0, 56, 5, 56, 16)
      ..lineTo(56, 30)
      ..cubicTo(56, 42, 48, 50, 36, 50)
      ..lineTo(16, 50)
      ..cubicTo(5, 50, 0, 55, 0, 66)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_EarPainter oldDelegate) => color != oldDelegate.color;
}
