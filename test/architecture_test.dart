// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The look draws and decides nothing: it reads the behavior from the shell
/// and never reaches into its files.
void main() {
  test('the look uses other packages by their public API only', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final line in file.readAsLinesSync())
            if (line.startsWith('import ') &&
                (line.contains('package:flutter/material') ||
                    RegExp(r'package:\w+/src/').hasMatch(line)))
              '${file.path}: $line',
    ];
    expect(offenders, isEmpty);
  });
}
