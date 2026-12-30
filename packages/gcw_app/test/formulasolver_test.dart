import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

const _storeKey = 'v1/tool_data/formulasolver';

const _group = {
  'id': 1,
  'name': 'GC123',
  'formulas': [
    {'id': 1, 'formula': 'N 52° [A].[B] E 13° 4.[A*B]', 'name': 'Final'},
  ],
  'values': [
    {'id': 1, 'key': 'A', 'value': '12'},
    {'id': 2, 'key': 'B', 'value': '42'},
  ],
};

Finder _k(String name) => find.byKey(ValueKey('formulasolver.$name'));

Future<List<Object?>> _saved(KeyValueStore store) async =>
    (jsonDecode((await store.readString(_storeKey))!) as Map)['data']
        as List<Object?>;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  final field = find.descendant(
    of: key == 'text' ? find.byKey(const ValueKey('dialog.text')) : _k(key),
    matching: find.byType(EditableText),
  );
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Gruppe anlegen, Formel und Werte eingeben', (tester) async {
    final services = inMemoryServices();
    await pumpTool(tester, 'formulasolver', services: services);
    expect(find.textContaining('No groups yet'), findsOneWidget);

    await _tap(tester, _k('create'));
    await _type(tester, 'text', 'GC123');
    await _tap(tester, find.byKey(const ValueKey('dialog.done')));
    expect(find.text('GC123'), findsOneWidget);
    expect(_k('unsaved'), findsNothing);

    await _tap(tester, _k('formula_add'));
    await _type(tester, 'formula', 'A+AB');
    await _tap(tester, find.byKey(const ValueKey('dialog.done')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Cannot be calculated'), findsOneWidget);

    // Der nächste Buchstabe steht schon da.
    for (final value in ['1', '2']) {
      await _type(tester, 'new_value', value);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('= 13'), findsOneWidget);

    await _type(tester, 'value_text.1', '5');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('= 16'), findsOneWidget);

    final [saved as Map<String, Object?>] = await _saved(services.storage);
    expect(saved['name'], 'GC123');
    expect(saved['formulas'], [
      {'id': 1, 'formula': 'A+AB'},
    ]);
    expect(saved['values'], [
      {'id': 1, 'key': 'A', 'value': '1'},
      {'id': 2, 'key': 'B', 'value': '5'},
    ]);

    await _tap(tester, _k('back'));
    expect(find.text('1 formulas, 2 values'), findsOneWidget);
    await _tap(tester, _k('group.1'));
    expect(find.text('= 16'), findsOneWidget);

    await _tap(tester, _k('menu.group'));
    await _tap(tester, find.text('Delete'));
    await _tap(tester, find.byKey(const ValueKey('dialog.confirm')));
    expect(await _saved(services.storage), isEmpty);
    expect(_k('create'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Aus einem Link: erst nach dem Speichern in der Liste', (
    tester,
  ) async {
    final services = inMemoryServices();
    // Eine andere Gruppe hat schon die Nummer und den Namen.
    await services.storage.writeString(
      _storeKey,
      jsonEncode({
        'v': 1,
        'data': [
          {..._group, 'formulas': <Object?>[]},
        ],
      }),
    );
    await pumpTool(
      tester,
      'formulasolver',
      services: services,
      values: {'input': jsonEncode(_group)},
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('= N 52° 12.042 E 13° 4.504'), findsOneWidget);
    expect(find.byKey(const ValueKey('result.map')), findsOneWidget);

    await _type(tester, 'value_text.0', '13');
    expect(await _saved(services.storage), hasLength(1));

    await _tap(tester, _k('save'));
    expect(_k('unsaved'), findsNothing);
    final [first as Map, second as Map] = await _saved(services.storage);
    expect(first['formulas'], isEmpty);
    expect(second['id'], 2);
    expect(second['name'], 'GC123 (2)');
    expect(((second['values'] as List).first as Map)['value'], '13');
  });

  testWidgets('Mehrere Werte, Texte und Umschreiben', (tester) async {
    final services = inMemoryServices();
    await pumpTool(
      tester,
      'formulasolver',
      services: services,
      values: {
        'input': jsonEncode({
          'name': 'x',
          'formulas': [
            {'formula': '(A) x (2 x (A))'},
          ],
          'values': <Object?>[],
        }),
      },
    );
    await _type(tester, 'new_value', '1,3');
    await _tap(tester, _k('value_add'));
    await _type(tester, 'new_value', 'HUND');
    await _tap(tester, _k('value_add'));
    await _tap(tester, _k('quote.1'));
    expect(find.text('"HUND"'), findsOneWidget);

    await _tap(tester, _k('edit.1'));
    await _tap(tester, find.text('( ) → [ ]'));
    expect(find.text('[A] x [2 x (A)]'), findsOneWidget);
    await _tap(tester, find.text('x → *'));
    await _tap(tester, find.byKey(const ValueKey('dialog.done')));
    await tester.pump(const Duration(seconds: 1));
    await _tap(tester, find.text('2 results'));
    expect(find.text('= 1 * 2'), findsOneWidget);
    expect(find.text('= 3 * 6'), findsOneWidget);
    expect(find.text('A = 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Export der alten App einfügen', (tester) async {
    final services = inMemoryServices();
    await pumpTool(tester, 'formulasolver', services: services);
    await _tap(tester, _k('import'));
    await _type(tester, 'text', 'kein JSON');
    await _tap(tester, find.byKey(const ValueKey('dialog.done')));
    expect(find.text('This is not a formula group.'), findsOneWidget);
    await _type(tester, 'text', jsonEncode(_group).replaceAll('"', '“'));
    await _tap(tester, find.byKey(const ValueKey('dialog.done')));
    expect(find.text('GC123'), findsOneWidget);
    expect(await _saved(services.storage), [_group]);
  });

  testWidgets('Unlesbarer Speicher bleibt unangetastet (STATE-011)', (
    tester,
  ) async {
    final services = inMemoryServices();
    const newer = '{"v":2,"data":[]}';
    await services.storage.writeString(_storeKey, newer);
    await pumpTool(tester, 'formulasolver', services: services);
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(await services.storage.readString(_storeKey), newer);
  });

  testWidgets('Werkzeuge: eigene Zeile für den Formelrechner', (tester) async {
    await pumpApp(tester, size: const Size(500, 2000));
    await visit(tester, '/tools');
    await _tap(tester, find.byKey(const ValueKey('tools.formulasolver')));
    expect(find.byKey(const ValueKey('view.formulasolver')), findsOneWidget);
  });

  testWidgets('Werte aus Gade übernehmen und speichern', (tester) async {
    final services = await pumpApp(tester);
    await visit(tester, '/tool/gade?input=0508630');
    await run(tester);
    await _tap(tester, find.byKey(const ValueKey('open_tool.formulasolver')));
    expect(find.text('Gade'), findsOneWidget);
    await _tap(tester, _k('save'));
    expect(_k('unsaved'), findsNothing);
    final [group] = (await _saved(services.storage))
        .cast<Map<String, Object?>>();
    expect((group['values'] as List).length, 12);
  });
}
