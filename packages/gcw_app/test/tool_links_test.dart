// Knopf unter dem Ergebnis: von der Prüfziffer zur Wagennummer.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/l10n.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  testWidgets('UPC öffnet „Binärcode zu Bild“', (tester) async {
    final opened = <OpenToolAction>[];
    await pumpTool(
      tester,
      'universalproductcode',
      onOpenTool: (action) async => opened.add(action),
    );
    await enter(tester, 'input', '036000291452');
    await run(tester);
    final button = find.byKey(const ValueKey('open_tool.binary2image'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    expect(opened.single.toolId, 'binary2image');
    expect('${opened.single.values['input']}', contains('101000'));
  });

  for (final (id, values, cell, action) in [
    (
      'iau_constellation',
      <String, Object?>{},
      'Eagle',
      const OpenToolAction('iau_single_constellation', {
        'constellation': 'aquila',
      }),
    ),
    (
      'periodictable_dataview',
      <String, Object?>{'filter': 'liquid'},
      'Mercury (Hg, 80)',
      const OpenToolAction('periodictable', {'element': 'Hg'}),
    ),
  ]) {
    testWidgets('$id: $cell antippen', (tester) async {
      final opened = <OpenToolAction>[];
      await pumpTool(
        tester,
        id,
        values: values,
        onOpenTool: (action) async => opened.add(action),
      );
      await run(tester);
      final link = find.byKey(ValueKey('gcw_table.link.$cell'));
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      expect(opened, [action]);
    });
  }

  test('Verlinkte Namen sind in jeder Sprache eindeutig', () async {
    for (final id in ['iau_constellation', 'periodictable_dataview']) {
      final entry = await inMemoryServices().loadTool(id);
      final done = await entry
          .runValues(const {}, RunContext())
          .firstWhere((event) => event is RunDone);
      final links = ((done as RunDone).output as TableOutput).links!;
      for (final locale in supportedLocales) {
        await ensureLocale(locale);
        final names = {for (final key in links.values.keys) tr(locale, key)};
        expect(names, hasLength(links.values.length), reason: '$id $locale');
      }
    }
  });

  testWidgets('Symboltabelle öffnet „Symbole im Bild ersetzen“', (
    tester,
  ) async {
    const path = 'lib/tools/symbol_tables/zamonian/assets/zamonian.zip';
    final opened = <OpenToolAction>[];
    await pumpTool(
      tester,
      'symboltables_zamonian',
      services: inMemoryServices(
        assets: InMemoryAssetSource(const {}, {
          path: File('../gcw_core/$path').readAsBytesSync(),
        }),
      ),
      onOpenTool: (action) async => opened.add(action),
    );
    final button = find.byKey(const ValueKey('symbols.open_replacer'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    expect(opened, [
      const OpenToolAction('symbol_replacer', {
        'source': 'table',
        'table': 'zamonian',
      }),
    ]);
  });
}
