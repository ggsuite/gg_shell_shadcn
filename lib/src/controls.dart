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
import 'package:shadcn_ui/shadcn_ui.dart';

import 'shell_theme.dart';

// #############################################################################
/// The controls of a place, one below the other on a card.
///
/// Which ones there are, what they are called and what they accept comes from
/// the UI tree. A place only decides where they are.
class ElementList extends StatelessWidget {
  /// Constructor
  /// - [place] The place whose elements are shown
  /// - [only] The keys of the elements to be shown. By default all.
  const ElementList({super.key, required this.place, this.only});

  /// The place whose elements are shown
  final Tree<Json> place;

  /// The keys of the elements to be shown
  final Set<String>? only;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => TreeBuilder<int>(
    read: () => Object.hashAll(_elements),
    builder: (context, _) => ShellCard(
      children: [
        for (final element in _elements)
          ElementControl(element, key: ValueKey(element.path)),
      ],
    ),
  );

  // ...........................................................................
  Iterable<Tree<Json>> get _elements =>
      ShellReader.elementsOf(place).where((e) => only?.contains(e.key) ?? true);
}

// #############################################################################
/// Rows on a card, divided by lines
class ShellCard extends StatelessWidget {
  /// Constructor
  const ShellCard({super.key, required this.children});

  /// The rows
  final List<Widget> children;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.shellTheme.colors.card,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: context.shellTheme.colors.border),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const ShellLine(),
          child,
        ],
      ],
    ),
  );
}

// #############################################################################
/// A thin line
class ShellLine extends StatelessWidget {
  /// Constructor
  /// - [isOfFrame] Is it a line of the frame and not one on a card?
  const ShellLine({super.key, this.isOfFrame = false});

  /// Is it a line of the frame?
  final bool isOfFrame;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final colors = context.shellTheme.colors;
    return SizedBox(
      height: 1,
      child: ColoredBox(color: isOfFrame ? colors.line : colors.border),
    );
  }
}

// #############################################################################
/// The controls of this look
Widget buildLabel(BuildContext context, ShellControl control) =>
    ControlRow(control: control, child: const SizedBox());

/// A switch
Widget buildToggle(BuildContext context, ShellControl control) => ControlRow(
  control: control,
  child: ShadSwitch(value: control.value == true, onChanged: control.set),
);

/// A choice, shown as its style says
Widget buildChoice(BuildContext context, ShellControl control) =>
    _Choice(control);

/// A number to be dragged
Widget buildNumber(BuildContext context, ShellControl control) =>
    ControlRow(control: control, child: _Number(control));

/// A text to be typed
Widget buildTextField(BuildContext context, ShellControl control) =>
    ControlRow(control: control, child: _TextField(control));

/// A button running an action
Widget buildTrigger(BuildContext context, ShellControl control) =>
    _Trigger(control);

// #############################################################################
/// The name of a control, where its value comes from, and the control. Use it
/// for controls of your own, too.
class ControlRow extends StatelessWidget {
  /// Constructor
  const ControlRow({super.key, required this.control, required this.child});

  /// What the row is about
  final ShellControl control;

  /// What the user touches
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        Expanded(flex: 2, child: _Label(control)),
        const SizedBox(width: 12),
        // Long options become smaller instead of being cut off
        Expanded(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: child,
          ),
        ),
      ],
    ),
  );
}

// #############################################################################
class _Label extends StatelessWidget {
  const _Label(this.control);

  final ShellControl control;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final inheritedFrom = control.inheritedFrom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          control.label,
          style: context.shellTheme.row,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (inheritedFrom != null)
          Text(
            fillText(
              context.shellText(ShellText.inheritedFrom),
              (_) => inheritedFrom,
            ),
            style: context.shellTheme.small,
          ),
        if (control.overrides)
          Semantics(
            button: true,
            child: GestureDetector(
              onTap: control.reset,
              child: Text(
                context.shellText(ShellText.ownValue),
                style: context.shellTheme.small.copyWith(
                  color: context.shellTheme.colors.accent,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// #############################################################################
/// A choice. How it is shown depends on its options.
class _Choice extends StatelessWidget {
  const _Choice(this.control);

  final ShellControl control;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => switch (control.style) {
    'list' => Column(
      children: [
        for (final (index, option) in control.options.indexed) ...[
          if (index > 0) const ShellLine(),
          _listOption(context, option),
        ],
      ],
    ),
    'grid' => Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Label(control),
          const SizedBox(height: 6),
          _grid(control.options),
        ],
      ),
    ),
    _ => ControlRow(
      control: control,
      child: _segments(context, control.options),
    ),
  };

  // ...........................................................................
  /// An option that can be tapped. A screen reader hears that it is one of
  /// several and whether it is the chosen one.
  Widget _option(ShellOption option, {required Widget child}) => Semantics(
    button: true,
    inMutuallyExclusiveGroup: true,
    selected: option.isChosen,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => control.set(option.value),
      child: child,
    ),
  );

  // ...........................................................................
  Widget _listOption(BuildContext context, ShellOption option) => _option(
    option,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: option.isChosen ? 5 : 1.5,
                color: option.isChosen
                    ? context.shellTheme.colors.accent
                    : context.shellTheme.colors.pending,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(option.label, style: context.shellTheme.row)),
        ],
      ),
    ),
  );

  // ...........................................................................
  Widget _grid(List<ShellOption> options) => LayoutBuilder(
    builder: (context, constraints) {
      const perRow = 8;
      const gap = 4.0;
      final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final option in options)
            _option(
              option,
              child: Container(
                width: width.floorToDouble(),
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: option.isChosen
                      ? context.shellTheme.colors.text
                      : null,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: context.shellTheme.colors.border),
                ),
                child: Text(
                  option.label,
                  style: context.shellTheme.small.copyWith(
                    color: option.isChosen
                        ? context.shellTheme.colors.background
                        : context.shellTheme.colors.text,
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  // ...........................................................................
  Widget _segments(BuildContext context, List<ShellOption> options) =>
      Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: context.shellTheme.colors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.shellTheme.colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              _option(
                option,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 32),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: option.isChosen
                        ? context.shellTheme.colors.raised
                        : null,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    option.label,
                    style: context.shellTheme.small.copyWith(
                      color: option.isChosen
                          ? context.shellTheme.colors.text
                          : context.shellTheme.colors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

// #############################################################################
/// A number to be dragged. All changes of one drag are undone together.
class _Number extends StatefulWidget {
  const _Number(this.control);

  final ShellControl control;

  @override
  State<_Number> createState() => _NumberState();
}

class _NumberState extends State<_Number> {
  final _gesture = ShellGesture();
  late final ShadSliderController _controller = ShadSliderController(
    initialValue: _current,
  );

  ShellControl get _control => widget.control;
  double get _current => ((_control.value as num?) ?? _control.min).toDouble();

  // ...........................................................................
  @override
  void didUpdateWidget(_Number oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.value != _current) {
      _controller.value = _current;
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ...........................................................................
  void _set(double position) {
    final steps = ((position - _control.min) / _control.step).round();
    _control.set(
      _control.min + steps * _control.step,
      gesture: _gesture.of(_control),
    );
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 170,
        child: ShadSlider(
          controller: _controller,
          min: _control.min.toDouble(),
          max: _control.max.toDouble(),
          onChangeStart: (_) => _gesture.start(),
          onChanged: _set,
        ),
      ),
      SizedBox(
        width: 58,
        child: Text(
          [_textOf(_control.value), ?_control.unit].join(' '),
          textAlign: TextAlign.right,
          style: context.shellTheme.row,
        ),
      ),
    ],
  );

  // ...........................................................................
  static String _textOf(Object? value) => switch (value) {
    null => '',
    double() => value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2),
    _ => '$value',
  };
}

// #############################################################################
/// A text to be typed. What is typed in one go is undone together.
class _TextField extends StatefulWidget {
  const _TextField(this.control);

  final ShellControl control;

  @override
  State<_TextField> createState() => _TextFieldState();
}

class _TextFieldState extends State<_TextField> {
  late final _controller = TextEditingController(text: _current);
  late final _focusNode = FocusNode()..addListener(_gesture.start);
  final _gesture = ShellGesture();

  String get _current => (widget.control.value as String?) ?? '';

  // ...........................................................................
  void _set(String text) =>
      widget.control.set(text, gesture: _gesture.of(widget.control));

  // ...........................................................................
  @override
  void didUpdateWidget(_TextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != _current) {
      _controller.text = _current;
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    child: ShadInput(
      controller: _controller,
      focusNode: _focusNode,
      maxLength: widget.control.maxLength,
      onChanged: _set,
    ),
  );
}

// #############################################################################
class _Trigger extends StatelessWidget {
  const _Trigger(this.control);

  final ShellControl control;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final action = control.action;
    final color = action['isDestructive'] == true
        ? context.shellTheme.colors.danger
        : context.shellTheme.colors.text;

    return Opacity(
      opacity: action['isEnabled'] == true ? 1 : 0.35,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            ShellIcon(action['icon'] as String, size: 16, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                control.label,
                style: context.shellTheme.row.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// #############################################################################
/// A trigger shown as a small button with an icon only
class ElementButton extends StatelessWidget {
  /// Constructor
  const ElementButton(this.element, {super.key});

  /// The element
  final Tree<Json> element;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ElementAction(
    element,
    builder: (context, control) {
      final action = control.action;
      return Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.shellTheme.colors.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.shellTheme.colors.border),
        ),
        child: Opacity(
          opacity: action['isEnabled'] == true ? 1 : 0.35,
          child: ShellIcon(
            action['icon'] as String,
            size: 16,
            color: context.shellTheme.colors.text,
          ),
        ),
      );
    },
  );
}
