// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'shell_theme.dart';

// #############################################################################
/// A button of the header: an icon in a small box
class HeaderButton extends StatelessWidget {
  /// Constructor
  /// - [isActive] Is what the button switches on or opens there right now?
  const HeaderButton({
    super.key,
    required this.icon,
    this.isEnabled = true,
    this.isActive = false,
  });

  /// The id of the icon
  final String icon;

  /// Can it be used right now?
  final bool isEnabled;

  /// Is what the button switches on or opens there right now?
  final bool isActive;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final colors = context.shellTheme.colors;
    return Container(
      width: 28,
      height: 28,
      margin: const EdgeInsets.only(right: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isActive ? colors.accent : colors.card,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: colors.border),
      ),
      child: Opacity(
        opacity: isEnabled ? 1 : 0.3,
        child: ShellIcon(
          icon,
          size: 16,
          color: isActive ? colors.background : colors.text,
        ),
      ),
    );
  }
}

// #############################################################################
/// The button that opens the menu of the place. It is not there where no place
/// offers one.
class ShellMenuButton extends StatefulWidget {
  /// Constructor
  const ShellMenuButton({super.key});

  @override
  State<ShellMenuButton> createState() => _ShellMenuButtonState();
}

class _ShellMenuButtonState extends State<ShellMenuButton> {
  final _popover = ShadPopoverController();

  // ...........................................................................
  @override
  void dispose() {
    _popover.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: 'slots/menu',
    builder: (context, menu) => ShellNodeBuilder<Object?>(
      path: 'slots/menuGlobal',
      builder: (context, menuGlobal) {
        final groups = [
          for (final group in [...menu! as List, ...menuGlobal! as List])
            (group as List).cast<Json>(),
        ];
        return groups.isEmpty ? const SizedBox() : _buildButton(groups);
      },
    ),
  );

  // ...........................................................................
  Widget _buildButton(List<List<Json>> groups) {
    final colors = context.shellTheme.colors;
    return ShadPopover(
      controller: _popover,
      padding: const EdgeInsets.symmetric(vertical: 6),
      anchor: const ShadAnchor(
        childAlignment: Alignment.topRight,
        overlayAlignment: Alignment.bottomRight,
        offset: Offset(-6, 6),
      ),
      decoration: ShadDecoration(
        color: colors.hint,
        border: ShadBorder.all(
          color: colors.hintBorder,
          radius: BorderRadius.circular(12),
        ),
      ),
      popover: (context) => ShellMenu(groups: groups, onDone: _popover.hide),
      child: ListenableBuilder(
        listenable: _popover,
        builder: (context, _) => ShellTarget(
          label: context.text(context.runtime.shell.texts[ShellText.menu]),
          isSelected: _popover.isOpen,
          onTap: _popover.toggle,
          child: HeaderButton(
            icon: 'ellipsisVertical',
            isActive: _popover.isOpen,
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// Groups of actions below each other, with a line between the groups.
///
/// An action that is not possible right now says why. One with children shows
/// them below itself when it is tapped.
class ShellMenu extends StatefulWidget {
  /// Constructor
  /// - [groups] The actions as the shell describes them
  /// - [onDone] Is called when an action was run
  const ShellMenu({super.key, required this.groups, required this.onDone});

  /// The actions as the shell describes them
  final List<List<Json>> groups;

  /// Is called when an action was run
  final VoidCallback onDone;

  @override
  State<ShellMenu> createState() => _ShellMenuState();
}

class _ShellMenuState extends State<ShellMenu> {
  /// The id of the action whose children are shown
  String? _opened;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: 200,
        maxWidth: 320,
        maxHeight: math.max(100, height - 80),
      ),
      child: IntrinsicWidth(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, group) in widget.groups.indexed) ...[
                if (index > 0)
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    color: context.shellTheme.colors.hintBorder,
                  ),
                for (final entry in group) ..._buildEntry(entry),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ...........................................................................
  List<Widget> _buildEntry(Json entry) {
    final id = entry['action'] as String;
    final children = (entry['children'] as List?)?.cast<Json>() ?? const [];
    final isOpen = children.isNotEmpty && _opened == id;
    return [
      _MenuEntry(
        entry,
        key: ValueKey(id),
        isOpen: children.isEmpty ? null : isOpen,
        onTap: children.isEmpty
            ? () => _run(entry)
            : () => setState(() => _opened = isOpen ? null : id),
      ),
      if (isOpen)
        for (final child in children)
          _MenuEntry(
            child,
            key: ValueKey('$id/${child['action']}'),
            isChild: true,
            onTap: () => _run(child),
          ),
    ];
  }

  // ...........................................................................
  void _run(Json entry) {
    final shell = context.runtime.shell;
    final place = shell.tree.childByPathOrNull(entry['place'] as String);
    widget.onDone();
    shell.run(entry['action'] as String, place: place);
  }
}

// #############################################################################
class _MenuEntry extends StatelessWidget {
  const _MenuEntry(
    this.entry, {
    super.key,
    this.isOpen,
    this.isChild = false,
    required this.onTap,
  });

  final Json entry;

  /// Are its children shown? Null if it has none.
  final bool? isOpen;

  final bool isChild;
  final VoidCallback onTap;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final theme = context.shellTheme;
    final isEnabled = entry['isEnabled'] == true;
    final reason = entry['reason'] as String?;
    final color = entry['isDestructive'] == true
        ? theme.colors.danger
        : theme.colors.text;

    return Semantics(
      label: entry['label'] as String,
      value: reason,
      button: true,
      enabled: isEnabled,
      selected: entry['isActive'] == true,
      expanded: isOpen,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isEnabled ? onTap : null,
          child: Padding(
            padding: EdgeInsets.fromLTRB(isChild ? 40 : 14, 8, 14, 8),
            child: Row(
              children: [
                Opacity(
                  opacity: isEnabled ? 1 : 0.4,
                  child: ShellIcon(
                    entry['isActive'] == true
                        ? 'check'
                        : entry['icon'] as String,
                    size: 16,
                    color: color,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Opacity(
                        opacity: isEnabled ? 1 : 0.4,
                        child: Text(
                          entry['label'] as String,
                          style: theme.row.copyWith(color: color),
                        ),
                      ),
                      if (reason != null) Text(reason, style: theme.small),
                    ],
                  ),
                ),
                if (isOpen case final isOpen?)
                  RotatedBox(
                    quarterTurns: isOpen ? 1 : 0,
                    child: ShellIcon(
                      'chevronRight',
                      size: 16,
                      color: theme.colors.muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
