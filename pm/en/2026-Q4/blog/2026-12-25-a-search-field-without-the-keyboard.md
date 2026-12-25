<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# A search field without the keyboard

## Motivation

- A place can ask for an open search field. The field of the header took the
  focus whenever it appeared, so a phone would open its keyboard with the place

## Strategy

- The shell knows who has opened the field and says so in the slot `search` as
  `takesFocus`. The header follows it

## `ShellHeader`

- The field takes the focus when the user has opened it
- A field that is open because of its place waits for a tap

## Dependency updates

- `gg_shell_core`: `rent(searchIsOpen:)` and `takesFocus` of the slot `search`
