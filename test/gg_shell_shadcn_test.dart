// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:flutter_test/flutter_test.dart' show expect, group, test;

void main() {
  group('GgShellShadcn', () {
    test('greets with the greeting', () {
      expect(const GgShellShadcn(greeting: 'Hi').greet('Ada'), 'Hi, Ada!');
    });

    test('example() greets with Hello', () {
      expect(GgShellShadcn.example().greet('Ada'), 'Hello, Ada!');
      expect(GgShellShadcn.example(greeting: 'Hey').greeting, 'Hey');
    });
  });
}
