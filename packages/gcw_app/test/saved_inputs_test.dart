// Eingaben mit Namen speichern (`ToolDefinition.savedInputs`).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/saved_inputs.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/tool_data.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _name(WidgetTester tester, String name) async {
  await tester.enterText(_key('dialog.text'), name);
  await tester.tap(_key('dialog.done'));
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String field, String text) async {
  await tester.enterText(
    find.descendant(
      of: _key('field:$field'),
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

String _field(WidgetTester tester, String field) => tester
    .widget<EditableText>(
      find.descendant(
        of: _key('field:$field'),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

ToolDataStore _data(AppServices services, String id) =>
    ToolDataStore(services.storage, id);

void main() {
  testWidgets('Liste speichern, ersetzen, umbenennen, öffnen, löschen', (
    tester,
  ) async {
    final services = await pumpApp(tester);
    await visit(tester, '/tool/randomizer_lists');
    final save = tester.widget<TextButton>(_key('saved.save'));
    expect(save.onPressed, isNull); // leer
    expect(_key('saved.open'), findsNothing);

    await _enter(tester, 'items', 'eins\nzwei');
    await _tap(tester, 'saved.save');
    await _name(tester, ''); // bleibt offen
    expect(_key('dialog.text'), findsOneWidget);
    await _name(tester, 'Team');

    final data = _data(services, 'randomizer_lists');
    expect(await data.read(), [
      {
        'name': 'Team',
        'values': {'items': 'eins\nzwei'},
      },
    ]);

    await _enter(tester, 'items', 'drei');
    await _tap(tester, 'saved.save');
    await _name(tester, 'Team');
    await _tap(tester, 'dialog.confirm');
    expect((await readSavedInputs(data)).single.values, {'items': 'drei'});

    await _enter(tester, 'items', '');
    await _tap(tester, 'saved.open');
    await _tap(tester, 'saved.rename.Team');
    await _name(tester, 'Gruppe');
    await _tap(tester, 'saved.item.Gruppe');
    expect(_field(tester, 'items'), 'drei');

    await _tap(tester, 'saved.open');
    await _tap(tester, 'saved.delete.Gruppe');
    await _tap(tester, 'dialog.confirm');
    expect(await data.read(), isEmpty);
  });

  testWidgets('Eigenes Alphabet liegt bei den geteilten Daten (STATE-029)', (
    tester,
  ) async {
    final services = inMemoryServices();
    await writeSavedInputs(_data(services, 'shared/alphabets'), [
      (name: 'Mein', values: {'custom_alphabet': 'A = 1\nSCH = 5'}),
    ]);
    await pumpApp(tester, services: services);
    await visit(tester, '/tool/alphabet_values?input=SCHA');
    await _tap(tester, 'saved.open');
    await _tap(tester, 'saved.item.Mein');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('5 1 = 6'), findsOneWidget);
  });

  testWidgets('Öffnen setzt alle Felder; Unbekanntes entfällt', (tester) async {
    final services = inMemoryServices();
    await writeSavedInputs(_data(services, 'coords_variablecoordinate'), [
      (
        name: 'Final',
        values: {
          'coordinate': 'N 52 [A].0 E 13 0.0',
          'variables': 'A = 1-2',
          'bearing': '90',
          'distance': '2',
          'unit': 'mile',
          'reverse': true,
          'gibt_es_nicht': 1,
          'padding': 'schief',
        },
      ),
    ]);
    await pumpApp(tester, services: services);
    await visit(tester, '/tool/coords_variablecoordinate');
    await _tap(tester, 'saved.open');
    await _tap(tester, 'saved.item.Final');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(_field(tester, 'variables'), 'A = 1-2');
    expect(find.textContaining('(mi)'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('Unlesbares bleibt unverändert (STATE-011)', (tester) async {
    const key = 'v1/tool_data/randomizer_lists';
    const raw = '{"v":9,"data":[]}';
    final services = inMemoryServices();
    await services.storage.writeString(key, raw);
    await pumpApp(tester, services: services);
    await visit(tester, '/tool/randomizer_lists');
    await _enter(tester, 'items', 'eins');
    expect(_key('saved.save'), findsNothing);
    expect(find.textContaining('cannot be read'), findsOneWidget);
    expect(await services.storage.readString(key), raw);
  });
}
