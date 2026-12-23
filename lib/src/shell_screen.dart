// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'controls.dart';
import 'shell_header.dart';
import 'shell_hint_layer.dart';
import 'shell_theme.dart';

// #############################################################################
/// The whole screen: corner buttons, header, pages and footer.
///
/// It knows no place and no app. It shows what the scope `shell` of the
/// supply chain says.
class ShellScreen extends StatelessWidget {
  /// Constructor
  const ShellScreen({super.key, required this.pages});

  /// The regions and what lies over them
  final Widget pages;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final edge = EdgeInsets.symmetric(horizontal: edgeOf(context));

    // The keyboard of a phone covers the lower half of the screen. The pages
    // get what is left, so that a text field can scroll into view.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return ColoredBox(
      color: context.shellTheme.colors.background,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: keyboard),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ShellHeader(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 68),
                  child: ShellLine(isOfFrame: true),
                ),
                Expanded(
                  child: Padding(padding: edge, child: pages),
                ),
                if (keyboard == 0) ...[
                  Padding(
                    padding: edge,
                    child: const ShellLine(isOfFrame: true),
                  ),
                  Padding(padding: edge, child: const _Footer()),
                ],
              ],
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            child: ShellEar(slot: UiSlot.navLeft),
          ),
          const Positioned(
            top: 0,
            right: 0,
            child: ShellEar(slot: UiSlot.navRight, isRight: true),
          ),
          Positioned.fill(child: ShellHintLayer(hints: context.hints)),
          const Positioned.fill(child: _Prompt()),
        ],
      ),
    );
  }

  // ...........................................................................
  /// The space at the left and right. It keeps the content away from the
  /// camera of a phone, at both sides alike.
  static double edgeOf(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return [16.0, padding.left, padding.right].reduce(math.max);
  }
}

// #############################################################################
/// The help text of the place or of the element the user has touched
class _Footer extends StatelessWidget {
  const _Footer();

  // ...........................................................................
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 53,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: _Help()),
          ShellNodeBuilder<List<Json>>(
            path: 'log',
            builder: (context, log) =>
                _OutsideSign(lastCommand: log.lastOrNull),
          ),
        ],
      ),
    ),
  );
}

// #############################################################################
class _Help extends StatelessWidget {
  const _Help();

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: 'slots/help',
    builder: (context, help) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: help is Json
          ? Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: help['label'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: ' · ${help['text']}'),
                ],
              ),
              key: ValueKey(help['path']),
              style: context.shellTheme.help,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : const SizedBox(),
    ),
  );
}

// #############################################################################
/// Shows for a moment that somebody controls the app from outside
class _OutsideSign extends StatefulWidget {
  const _OutsideSign({required this.lastCommand});

  final Json? lastCommand;

  @override
  State<_OutsideSign> createState() => _OutsideSignState();
}

class _OutsideSignState extends State<_OutsideSign> {
  Timer? _timer;

  // ...........................................................................
  @override
  void didUpdateWidget(_OutsideSign oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.lastCommand, oldWidget.lastCommand)) {
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 2), () {
        setState(() => _timer = null);
      });
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    duration: const Duration(milliseconds: 200),
    opacity: _timer == null ? 0 : 1,
    child: ShellIcon('bot', size: 18, color: context.shellTheme.colors.accent),
  );
}

// #############################################################################
/// A question that has to be answered before something is destroyed
class _Prompt extends StatelessWidget {
  const _Prompt();

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: 'prompt',
    builder: (context, prompt) {
      if (prompt is! Json) {
        return const SizedBox();
      }

      final shell = context.runtime.shell;

      // The question covers everything, also for a screen reader
      return BlockSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => shell.run('prompt.no'),
          child: ColoredBox(
            color: const Color(0x99000000),
            child: Center(child: _buildCard(context, prompt)),
          ),
        ),
      );
    },
  );

  // ...........................................................................
  Widget _buildCard(BuildContext context, Json prompt) {
    final shell = context.runtime.shell;

    // A tap on the card itself is no answer
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.shellTheme.colors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.shellTheme.colors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              prompt['question'] as String,
              style: context.shellTheme.question,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ShadButton.secondary(
                  onPressed: () => shell.run('prompt.no'),
                  child: Text(context.text(shell.actions['prompt.no']!.label)),
                ),
                const SizedBox(width: 8),
                ShadButton.destructive(
                  onPressed: () => shell.run('prompt.yes'),
                  child: Text(context.text(shell.actions['prompt.yes']!.label)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
