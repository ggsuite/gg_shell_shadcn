<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# gg_shell_shadcn

[![pub package](https://img.shields.io/pub/v/gg_shell_shadcn.svg)](https://pub.dev/packages/gg_shell_shadcn)

The look of gg_shell with shadcn_ui: header, corner buttons, footer, controls,
tiles and icons, with colors and type of your choice.

## Motivation

`gg_shell` runs apps and leaves open how they look. This package answers
that, so that an app gets a complete surface without drawing anything:

- A header with title, toolbar, search and the dots of a workflow, two corner
  buttons, and a footer with help
- A page with all steps of a workflow in two columns, which the dots open
- Controls for switches, choices, numbers, texts and buttons
- Pages made of these controls, tiles, filtered tiles and search results

Take all of it, set your colors and your type, or keep the controls and draw a
frame of your own.

## Installation

```bash
flutter pub add gg_shell_shadcn
```

## Usage

Run an app with the look, in a color of your own:

```dart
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
```

## Limitations

- It ships a dark theme only. Light colors can be set, and the controls of
  `shadcn_ui` follow
- Sizes and shapes of the frame are fixed. Override `buildFrame` of
  `ShadcnLook` for another one
- The frame is made for landscape
- It ships the icons the shell itself needs. An app brings its own ones

## Documentation

- [API reference](https://pub.dev/documentation/gg_shell_shadcn/latest/)
- [Changelog](CHANGELOG.md)

## How it works

| You want to …                         | Use                                        |
| ------------------------------------- | ------------------------------------------ |
| set colors, family, sizes, weights    | `ShadcnShellTheme`, given to `ShadcnLook`  |
| read them in a view of your own       | `context.shellTheme`                       |
| draw a frame of your own              | extend `ShadcnLook`, override `buildFrame` |
| draw the menu of a place elsewhere    | `ShellMenuButton`, `ShellMenu`             |
| show the controls of a place          | `ElementPage`, `ElementList`               |
| open places                           | `PlaceTile`, `TileGrid`, `FilteredTiles`   |
| list files or other things like steps | `StepTiles`                                |
| show an icon of a font or an SVG      | `fontIcon`, `svgIcon`, `textIcon`          |

## Status

New. The API is used by few apps so far. Breaking changes come with a new
major version.

## License

MIT — see [LICENSE](LICENSE).
