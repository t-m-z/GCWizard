// Suchansicht `/search` (UIX-APP-009, ui:APP-65–76).
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/recent_searches.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_key('search'), text);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String _query(WidgetTester tester) =>
    tester.widget<TextField>(_key('search')).controller!.text;

void main() {
  testWidgets('Start öffnet sie mit Fokus; X, Esc und Zurück schließen sie', (
    tester,
  ) async {
    await pumpApp(tester);
    final closers = <Future<void> Function()>[
      () => _tap(tester, _key('search.close')),
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      () => tester.binding.handlePopRoute(),
    ];
    for (final close in closers) {
      await _tap(tester, _key('search'));
      expect(locationOf(tester), '/search');
      expect(tester.testTextInput.isVisible, isTrue);
      expect(_query(tester), isEmpty); // Text der letzten Suche ist weg
      expect(find.byType(BackButton), findsNothing);
      await _type(tester, 'morse');
      await close();
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/');
      expect(find.text('New here?'), findsOneWidget);
    }
  });

  testWidgets('Zahl, „gefunden über“, Leerkarte', (tester) async {
    await pumpApp(tester);
    await visit(tester, '/search');
    await _type(tester, 'mime');
    expect(find.text('1 hit'), findsOneWidget);
    expect(find.text('found via “mime”'), findsOneWidget);
    await _type(tester, 'rot13');
    expect(
      find.descendant(
        of: _key('tool.rotation_rot13'),
        matching: find.textContaining('found via'),
      ),
      findsNothing, // Treffer im Namen
    );
    await _type(tester, 'xyzxyz ');
    expect(find.text('No hits for “xyzxyz”.'), findsOneWidget);
  });

  testWidgets('Pfeil runter springt in die erste Zeile, Enter öffnet sie', (
    tester,
  ) async {
    await pumpApp(tester);
    await visit(tester, '/search');
    await _type(tester, 'rot13');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(locationOf(tester), '/tool/rotation_rot13');
    // Zurück: dieselben Treffer.
    await _tap(tester, find.byType(BackButton));
    expect(locationOf(tester), '/search');
    expect(_query(tester), 'rot13');
  });

  testWidgets('Mitglied einer Familie öffnet mit dieser Auswahl', (
    tester,
  ) async {
    await pumpApp(tester);
    await visit(tester, '/search');
    await _type(tester, 'fibonacci');
    expect(find.text('5 hits'), findsOneWidget);
    await _tap(tester, _key('tool.numbersequence_nth.fibonacci'));
    expect(locationOf(tester), '/tool/numbersequence_nth/fibonacci');
    expect(_key('field:position'), findsOneWidget);
  });

  testWidgets('Enter merkt den Begriff, Tippen trägt ihn ein', (tester) async {
    final services = await pumpApp(tester);
    await visit(tester, '/search');
    expect(find.text('Recent searches'), findsNothing);
    await _type(tester, ' Morse ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await _type(tester, 'nur getippt');
    await _type(tester, '');
    expect(find.text('Recent searches'), findsOneWidget);
    expect(_key('search.recent.nur getippt'), findsNothing);
    await _tap(tester, _key('search.recent.Morse'));
    expect(_query(tester), 'Morse');

    // „Verlauf löschen“ löscht auch die Begriffe.
    await visit(tester, '/settings');
    await tester.ensureVisible(find.text('Clear history and recent searches'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Clear history and recent searches'));
    await _tap(tester, _key('dialog.confirm'));
    expect(await RecentSearches(services.storage).load(), isEmpty);
  });

  testWidgets('leeres Feld: die drei zuletzt benutzten Tools', (tester) async {
    final services = inMemoryServices();
    for (final (i, id) in [
      'quadratic_equation',
      'base64',
      'beghilos',
      'hex_dump',
    ].indexed) {
      await services.storage.writeString(
        'v1/usage/$id',
        '{"v":1,"data":{"count":1,'
            '"lastUsed":"${DateTime(2026, 1, 1 + i).toIso8601String()}"}}',
      );
    }
    await pumpApp(tester, services: services);
    await visit(tester, '/search');
    for (final id in ['hex_dump', 'beghilos', 'base64']) {
      expect(_key('tool.$id'), findsOneWidget);
    }
    expect(_key('tool.quadratic_equation'), findsNothing);
  });

  testWidgets('360 dp und Textskala 3.0: kein Überlauf', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, size: const Size(360, 640));
    await visit(tester, '/search');
    for (final text in ['fibonacci', 'xyzxyz', '']) {
      await _type(tester, text);
      expect(tester.takeException(), isNull, reason: text);
    }
  });

  test('höchstens fünf Begriffe, ohne Duplikate, neuester zuerst', () async {
    final storage = InMemoryKeyValueStore();
    final searches = RecentSearches(storage);
    for (final term in ['a', 'b', 'c', 'd', 'e', 'f', '  ', 'D ']) {
      await searches.add(term);
    }
    expect(await searches.load(), ['D', 'f', 'e', 'c', 'b']);
    await storage.writeString('v1/usage.searches', '{');
    expect(await searches.load(), isEmpty);
  });
}
