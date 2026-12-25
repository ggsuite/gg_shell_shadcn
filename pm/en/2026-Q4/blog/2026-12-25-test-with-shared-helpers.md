<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Test with shared helpers

## Motivation

- The tests of this look had their own helpers: a shell on a small phone, a tap
  that waits, an icon found by its id, an end that leaves no timer behind
- `gg_shell_test` has them for everybody now

## Strategy

- Take what is general from the package: `testShell`, `showShell`,
  `tapAndSettle`, `find.shellIcon`
- Keep what belongs to this look in `test/garden.dart`: the garden, the SVG files
  and the corner button
- Keep `show` as one call of `showShell`, with the look and the garden as
  defaults, so that the tests read as before

```dart
await show(tester, at: '/beds');
await tester.tapAndSettle(find.shellIcon('search'));
```

## What is better

- A test that opens a place that does not exist fails at once
- The runtime is disposed when a test ends

## Dependency updates

- `gg_shell_test` 1.0.0 is a new dev dependency

## Open Points

- Nothing changes for those who use the package
