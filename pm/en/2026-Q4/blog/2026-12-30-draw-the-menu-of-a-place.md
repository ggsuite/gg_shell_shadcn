<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Draw the menu of a place

## Motivation

- A place can rent a menu now, and a look should show it without anything to be
  done by the app
- A search field that stays open needs a way to empty it, and room for what it
  has found

## Strategy

- Keep the frame complete, so that the packages can be tried without a look of
  one's own
- Draw reasons where they belong: in the entry, not in a bubble over the menu

## The menu

- `ShellMenuButton` is the last button of the header. It is there only where a
  place offers something
- `ShellMenu` lists the groups with a line between them. An action that is on has
  a check instead of its icon, one that destroys something is red
- An action that is not possible is dimmed and says why in a second line. A tap
  on it does nothing, and the menu stays
- The children of an action open below it. A second tap closes them
- An action with a question closes the menu, and the question comes as usual
- Both widgets are exported, for a frame of your own

## The search field

- What the place says about the result stands at the right
- A pinned field has a button that clears the text. The cursor stays in the field
- The magnifier is gone while the field is pinned, for there is nothing to open

## Dependency updates

- `gg_shell_core` brings the slots of the menu and the options of the search

## Open Points

- The children are shown below their parent and not in a menu beside it. On a
  small phone there is no room for two
