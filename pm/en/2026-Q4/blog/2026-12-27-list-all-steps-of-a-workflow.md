<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# List all steps of a workflow

## Motivation

- Each dot of a workflow was a button of its own, 16 pixels wide. It led only to
  steps the user had seen, and nothing said which step it was
- With many steps the dots ran out of the header

## Strategy

- Make one button of all dots and the text behind them, and let it open a page
  that says what the dots cannot: the names

## The dots

- The whole line is a button. A second tap closes the page again
- A screen reader reads it as one thing: "All steps, Setup, Step 2 of 3, 1 of 3
  done"
- Where the dots do not fit, words take their place: "Setup · Step 12 of 48"

## The page

- `StepTiles` shows the steps in two columns, the first half on the left. A
  screen reader goes down the left column before the right one
- A check stands for done, a dot in the accent color and a border for the current
  step, a red dot for one with a mistake, a lock for one that cannot be opened
  yet. A tap on a locked one says what is missing
- Above them it says how many are done. A long list starts with the current step
  in sight
- Narrower than 420 pixels there is one column

## For other lists

- `StepTiles` takes any `ShellStep`, e.g. one for each file the user goes
  through. `context.look.buildSteps` builds it without naming this package

## Dependency updates

- `gg_shell` draws pages that come from below, also over a part of the screen.
  This look needs no change for it

## Open Points

- The order of the columns is fixed: down, then right
