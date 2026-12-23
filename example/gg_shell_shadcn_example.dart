// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() => runApp(
  ShellApp(
    runtime: ShellRuntime(const HostModule(GardenModule())),
    title: 'Garden',
    // Only what differs from the default has to be given
    look: const ShadcnLook(
      theme: ShadcnShellTheme(colors: ShellColors(accent: Color(0xFF86EFAC))),
    ),
  ),
);

/// An app: it describes its places and controls, and draws nothing
class GardenModule extends AppModule {
  /// Constructor
  const GardenModule();

  @override
  String get key => 'garden';

  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: text('Garden', de: 'Garten'),
    children: [
      Ui.page(
        'beds',
        label: text('Beds', de: 'Beete'),
        help: text('What grows where.', de: 'Was wo wächst.'),
        undo: true,
        values: {'water': 30, 'soil': 'sand'},
        rents: rent(icon: 'garden.sprout', toolbar: ['undo', 'redo']),
        children: [
          Ui.number(
            'water',
            label: text('Water', de: 'Wasser'),
            value: '#water',
            min: 0,
            max: 100,
            unit: 'l',
          ),
          Ui.toggle(
            'mulch',
            label: text('Mulch', de: 'Mulch'),
            value: '#mulch',
          ),
          Ui.choice(
            'soil',
            label: text('Soil', de: 'Boden'),
            value: '#soil',
            options: [
              UiOption('sand', label: text('Sand')),
              UiOption('clay', label: text('Clay', de: 'Lehm')),
            ],
          ),
        ],
      ),
    ],
  );

  @override
  Map<String, ShellIconBuilder> get icons => {
    'garden.sprout': fontIcon(LucideIcons.sprout),
  };
}
