<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Draw a shell with shadcn_ui

## Motivation

- `gg_shell` runs apps and draws nothing. Most apps do not want to draw a
  frame and every control themselves
- Those that want a frame of their own still need switches, sliders and text
  fields that fit together

## Strategy

- Implement `ShellLook` completely, with the controls of `shadcn_ui`
- Keep frame, controls and theme apart, so that each can be used or replaced
  without the others
- Decide nothing here. Whether a button is there or a value is allowed is
  known to the shell

## The frame

- A header with title, toolbar and search, two corner buttons in the shape of
  an ear, and a footer with the help
- A workflow shows a dot for each step. Steps that were visited open on a tap
- Hints appear in a bubble next to what was touched and never leave the screen
- The footer makes room for the keyboard of a phone

## The controls

- Switch, choice, number, text and button. A choice is shown as segments, as a
  grid or as a list
- Each says where an inherited value comes from, and can go back to it
- `ElementPage` makes a page of them. Its free areas let touches through when
  the place shows what is behind it

## The theme

- `ShadcnShellTheme` holds the colors, and family, sizes and weights of the
  type. Name only what differs
- The theme of `shadcn_ui` follows from it, brightness included
- It can change while the app runs. Position and input are kept

## Icons

- Only the icons the shell needs are shipped
- `fontIcon`, `svgIcon` and `textIcon` make an icon of a font, a file or a
  few characters. Apps register them under ids of their own

## A frame of your own

- Extend `ShadcnLook` and override `buildFrame`. Controls, tiles and theme
  stay as they are

## Open Points

- There is no light theme, only the way to set light colors
- Sizes and shapes belong to the frame and cannot be set
- The frame is made for landscape
