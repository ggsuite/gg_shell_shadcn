// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:gg_tree_supply_chain/gg_tree_supply_chain.dart';
import 'package:supply_chain/supply_chain.dart';

/// A garden with every control and every part of the frame
class TestGarden extends AppModule {
  const TestGarden({this.showsBehind = false});

  /// Does the dialog show what is behind it?
  final bool showsBehind;

  @override
  String get key => 'garden';

  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: text('Garden', de: 'Garten'),
    view: 'start',
    rents: rent(
      icon: 'garden.rose',
      search: 'all',
      searchHint: 'Find something',
      toolbarGlobal: ['search'],
    ),
    children: [
      Ui.page(
        'beds',
        label: text('Beds', de: 'Beete'),
        help: 'All beds',
        undo: true,
        values: {'water': 30, 'soil': 'sand', 'name': 'South'},
        tile: tile(icon: 'check', color: '5eead4', summary: 'What grows'),
        rents: rent(toolbar: ['undo', 'redo']),
        children: [
          Ui.number(
            'water',
            label: text('Water', de: 'Wasser'),
            help: 'How much water',
            value: '#water',
            min: 0,
            max: 100,
            step: 0.5,
            unit: 'l',
          ),
          Ui.toggle('mulch', label: 'Mulch', value: '#mulch'),
          Ui.textField('name', label: 'Name', value: '#name'),
          Ui.trigger('clear', label: 'Clear it', action: 'clear'),
          Ui.trigger('never', label: 'Never', action: 'never'),
          Ui.element('note', label: 'A note'),
          Ui.dialog(
            'info',
            label: 'Info',
            showsBehind: showsBehind,
            children: [Ui.element('text', label: 'Info text')],
          ),
          Ui.page(
            'rose',
            label: 'Rose',
            tile: tile(icon: 'x'),
            values: {},
            children: [
              Ui.choice(
                'soil',
                label: 'Soil',
                value: '#soil',
                options: const [
                  UiOption('sand', label: 'Sand'),
                  UiOption('clay', label: 'Clay'),
                ],
              ),
              Ui.choice(
                'row',
                label: 'Row',
                value: '#row',
                options: UiOption.range(1, 10),
                style: UiChoiceStyle.grid,
              ),
              Ui.choice(
                'sun',
                label: 'Sun',
                value: '#sun',
                options: const [
                  UiOption('full', label: 'Full sun'),
                  UiOption('half', label: 'Half shade'),
                ],
                style: UiChoiceStyle.list,
              ),
            ],
          ),
        ],
      ),
      Ui.workflow(
        'setup',
        label: 'Setup',
        steps: [
          Ui.step('a', label: 'First', help: 'A', question: 'Which bed?'),
          Ui.step('b', label: 'Second', help: 'B', status: 'stepStatus'),
          Ui.step('c', label: 'Third', help: 'C'),
        ],
      ),
    ],
  );

  @override
  Map<String, PlaceBuilder> get views => {
    'start': (_, place) => ElementPage(
      place,
      below: [
        for (final child in place.children)
          if (UiNode(child).isPage) PlaceTile(child),
      ],
    ),
  };

  @override
  Map<String, ShellAction> get actions => {
    'clear': ShellAction(
      icon: 'x',
      label: 'Clear',
      confirmation: 'Clear the bed?',
      run: (c) => c.shell.edit(() => c.place.set('./#values/water', 0)),
    ),
    'never': ShellAction(
      icon: 'x',
      label: 'Never',
      blockedBy: (_) => 'It is winter',
      run: (_) {},
    ),
  };

  @override
  void onMount(MountedApp app) {
    const NodeBluePrint<Map<String, StepReport>>(
      key: 'stepStatus',
      initialProduct: {'/setup/b': StepReport(status: 'problem')},
    ).addTo(app.scope);
  }

  @override
  Map<String, SearchTenant> get searches => {
    'all': SearchTenant(
      results: (context, place, query) =>
          TreeSearchResults(below: place, query: query),
    ),
  };

  @override
  Map<String, ShellIconBuilder> get icons => {
    'garden.rose': svgIcon('icons/rose.svg'),
  };
}

/// Hands out the same SVG file whatever is asked for
class SvgBundle extends CachingAssetBundle {
  final List<String> asked = [];

  @override
  Future<ByteData> load(String key) async {
    asked.add(key);
    return ByteData.sublistView(
      utf8.encode(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 8 8"> '
        '<circle cx="4" cy="4" r="4"/></svg>',
      ),
    );
  }
}

/// Shows [module] on a small phone
Future<ShellRuntime> show(
  WidgetTester tester, {
  AppModule module = const TestGarden(),
  ShellLook look = const ShadcnLook(),
  String at = '/',
  List<String> languages = const ['en'],
}) async {
  tester.view
    ..physicalSize = const Size(844, 390)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final runtime = ShellRuntime(module, languages: languages);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: SvgBundle(),
      child: ShellApp(key: UniqueKey(), runtime: runtime, look: look),
    ),
  );
  runtime.shell.navigate(at);
  await tester.pumpAndSettle();
  return runtime;
}

/// The supply chain checks for a few milliseconds whether nodes take too
/// long. No timer must be left at the end of a test.
void testShell(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });

/// Taps and waits
Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// A corner button
Finder ear({required bool isRight}) =>
    find.byWidgetPredicate((e) => e is ShellEar && e.isRight == isRight);

/// An icon by its id
Finder icon(String id) =>
    find.byWidgetPredicate((e) => e is ShellIcon && e.id == id);
