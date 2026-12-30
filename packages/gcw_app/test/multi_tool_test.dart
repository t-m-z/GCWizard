// Multi-Decoder: Ergebnisse, eigene Auswahl, Speicher, Auswahl aus einem Link.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

const _storeKey = 'v1/tool_data/multi_tool';

Finder _k(String name) => find.byKey(ValueKey('multi_tool.$name'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<List<Object?>> _saved(KeyValueStore store) async =>
    (jsonDecode((await store.readString(_storeKey))!) as Map)['data']
        as List<Object?>;

Future<void> _store(KeyValueStore store, List<Object?> data) =>
    store.writeString(_storeKey, jsonEncode({'v': 1, 'data': data}));

const _reverse = {'id': 7, 'member': 'reverse', 'options': <String, Object>{}};

void main() {
  testWidgets('Standardauswahl rechnet, jeder Treffer mit Titel', (
    tester,
  ) async {
    await pumpTool(tester, 'multi_tool');
    expect(find.text('100 decoders active'), findsOneWidget);
    await enter(tester, 'input', 'Hello');
    await run(tester);
    expect(find.text('Uryyb'), findsWidgets);
    expect(find.text('ROT-X (13)'), findsOneWidget);
    expect(find.text('olleH'), findsWidgets);
  });

  testWidgets('Decoder hinzufügen, ändern, verschieben, entfernen', (
    tester,
  ) async {
    final services = inMemoryServices();
    await _store(services.storage, [_reverse]);
    await pumpTool(tester, 'multi_tool', services: services);
    expect(find.text('1 decoders active'), findsOneWidget);
    await _tap(tester, _k('toggle'));

    // Der einzige Decoder lässt sich nicht entfernen.
    await _tap(tester, _k('menu.7'));
    expect(find.text('Remove'), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await _tap(tester, _k('add'));
    await _tap(tester, _k('done'));
    expect(find.text('2 decoders active'), findsOneWidget);
    expect((await _saved(services.storage)).first, containsPair('id', 8));

    await _tap(tester, _k('menu.8'));
    await _tap(tester, find.text('Move down'));
    expect((await _saved(services.storage)).first, containsPair('id', 7));

    await _tap(tester, _k('menu.8'));
    await _tap(tester, find.text('Remove'));
    expect(await _saved(services.storage), [_reverse]);

    await enter(tester, 'input', 'Hello');
    await run(tester);
    expect(find.text('olleH'), findsWidgets);
    expect(find.text('Uryyb'), findsNothing);
  });

  testWidgets('Einstellung ändern, falsche Zahl bleibt im Dialog', (
    tester,
  ) async {
    final services = inMemoryServices();
    await _store(services.storage, [
      {
        'id': 3,
        'member': 'rotation',
        'options': {'shift': 13},
      },
    ]);
    await pumpTool(tester, 'multi_tool', services: services);
    await _tap(tester, _k('toggle'));
    await _tap(tester, _k('item.3'));
    final field = find.descendant(
      of: _k('option.shift'),
      matching: find.byType(EditableText),
    );
    await tester.enterText(field, '99');
    await _tap(tester, _k('done'));
    expect(_k('done'), findsOneWidget);
    await tester.enterText(field, '1');
    await _tap(tester, _k('done'));
    expect(_k('done'), findsNothing);
    expect(find.text('ROT-X (1)'), findsOneWidget);
    expect(await _saved(services.storage), [
      {
        'id': 3,
        'member': 'rotation',
        'options': {'shift': 1},
      },
    ]);
  });

  testWidgets('Auswahl aus einem Link ändert die eigene nicht', (tester) async {
    final services = inMemoryServices();
    await _store(services.storage, [_reverse]);
    await pumpTool(
      tester,
      'multi_tool',
      services: services,
      values: {'input': 'Hello', 'decoders': 'rotation shift=13\nrot5'},
    );
    expect(_k('foreign'), findsOneWidget);
    await _tap(tester, _k('toggle'));
    await _tap(tester, _k('menu.2'));
    await _tap(tester, find.text('Remove'));
    expect(await _saved(services.storage), [_reverse]);

    await _tap(tester, _k('keep'));
    expect(_k('foreign'), findsNothing);
    expect(
      (await _saved(services.storage)).single,
      containsPair('member', 'rotation'),
    );
  });

  testWidgets('zurück zur eigenen und zur Standardauswahl', (tester) async {
    final services = inMemoryServices();
    await _store(services.storage, [_reverse]);
    await pumpTool(
      tester,
      'multi_tool',
      services: services,
      values: {'input': 'Hello', 'decoders': 'rot5'},
    );
    await _tap(tester, _k('mine'));
    expect(_k('foreign'), findsNothing);
    await run(tester);
    expect(find.text('olleH'), findsWidgets);
    await _tap(tester, _k('toggle'));
    await _tap(tester, _k('reset'));
    await _tap(tester, _k('reset_confirm'));
    expect(find.text('100 decoders active'), findsOneWidget);
    expect(await _saved(services.storage), isEmpty);
  });

  testWidgets('kaputte Daten bleiben liegen', (tester) async {
    final services = inMemoryServices();
    await services.storage.writeString(_storeKey, 'kaputt');
    await pumpTool(tester, 'multi_tool', services: services);
    expect(find.textContaining('could not be read'), findsOneWidget);
    await _tap(tester, _k('toggle'));
    await _tap(tester, _k('menu.1'));
    await _tap(tester, find.text('Remove'));
    expect(await services.storage.readString(_storeKey), 'kaputt');
  });

  testWidgets('unbekannter Decoder: das Feld selbst zeigt den Fehler', (
    tester,
  ) async {
    await pumpTool(
      tester,
      'multi_tool',
      values: {'input': 'Hello', 'decoders': 'zzz'},
    );
    await run(tester);
    expect(find.text('zzz'), findsWidgets);
    expect(find.textContaining('not available'), findsWidgets);
  });

  testWidgets('Bilder und nichts Passendes', (tester) async {
    await pumpTool(
      tester,
      'multi_tool',
      values: {'input': '10\n01', 'decoders': 'binary2image'},
    );
    await run(tester);
    expect(find.byKey(const ValueKey('result.image')), findsOneWidget);
    await enter(tester, 'input', 'x');
    await run(tester);
    expect(find.textContaining('No decoder fits'), findsOneWidget);
  });

  testWidgets('Koordinate im Format und Ellipsoid der Einstellungen', (
    tester,
  ) async {
    Future<void> show(String format, String ellipsoid) async {
      final services = inMemoryServices();
      await services.storage.writeString('v1/settings/coord.default', format);
      await services.storage.writeString(
        'v1/settings/coord.ellipsoid',
        ellipsoid,
      );
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, services: services);
      await visit(
        tester,
        '/tool/multi_tool?input=33%20U%20391404.0164%205817700'
        '&decoders=coordinate',
      );
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    Finder result(String text) => find.descendant(
      of: _k('result.0'),
      matching: find.textContaining(text),
    );
    final ellipsoid = find.byKey(const ValueKey('field:ellipsoid'));
    await show('coords_dmm', 'WGS84');
    expect(
      find.textContaining(RegExp(r"^N 52° \d\d\.\d{3}' E")),
      findsOneWidget,
    );
    expect(ellipsoid, findsNothing);
    await show('coords_utm', 'WGS84');
    expect(result('33 U 391404.016'), findsOneWidget);
    // Hin und zurück mit demselben Ellipsoid ergibt wieder die Eingabe.
    await show('coords_utm', 'Bessel 1841');
    expect(result('33 U 391404.016'), findsOneWidget);
    expect(ellipsoid, findsOneWidget);
  });
}
