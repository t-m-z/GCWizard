// Tabs als Bottom-Sheet (ADR-0049 Nr. 1–4, NAV-030/031): feste Kopfzeile,
// aktueller Tab hervorgehoben, Textvorschau aus dem Snapshot, Vorschau nach
// dem Neustart, „Neu“ über die Werkzeugliste, „Alle schließen“.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/main.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

final _sheet = find.byKey(const ValueKey('tabs.sheet'));

/// Legt Tabs vorab im Speicher ab (wie vor einem Neustart).
Future<TabsController> _seed(
  AppServices services,
  List<(String, Map<String, Object?>)> tabs,
) async {
  final seed = TabsController(services);
  for (final (id, values) in tabs) {
    seed.duplicate(await services.loadTool(id), values);
  }
  return seed;
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Tabs'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Kopfzeile bleibt sichtbar, auch wenn die Liste scrollt', (
    tester,
  ) async {
    final services = inMemoryServices();
    await _seed(services, [
      for (var i = 0; i < 30; i++) ('rotation_rot13', {'input': 'T$i'}),
    ]);
    await pumpApp(tester, services: services, size: const Size(500, 700));
    await _openSheet(tester);
    expect(
      find.byKey(const ValueKey('tabs.new')).hitTestable(),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('tabs.close_all')).hitTestable(),
      findsOneWidget,
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('T0'), findsNothing); // gescrollt …
    expect(
      find.byKey(const ValueKey('tabs.new')).hitTestable(),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('tabs.close_all')).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('aktueller Tab ist hervorgehoben (Auswahl, nicht nur Farbe)', (
    tester,
  ) async {
    final services = inMemoryServices();
    final seed = await _seed(services, [
      ('rotation_rot13', {'input': 'AAA'}),
      ('rotation_rot13', {'input': 'BBB'}),
    ]);
    // Breit: die Seitenleiste bleibt im Tool sichtbar, das Sheet ist erreichbar.
    await pumpApp(tester, services: services, size: const Size(800, 900));
    await tester.tap(find.byKey(const ValueKey('nav.tabs')));
    await tester.pumpAndSettle();
    final second = seed.tabs[1].id;
    await tester.tap(find.byKey(ValueKey('tabs.$second')));
    await tester.pumpAndSettle(); // Sheet zu, zweiter Tab gezeigt
    await tester.tap(find.byKey(const ValueKey('nav.tabs')));
    await tester.pumpAndSettle();
    ListTile tile(String id) => tester.widget<ListTile>(
      find.descendant(
        of: find.byKey(ValueKey('tabs.$id')),
        matching: find.byType(ListTile),
      ),
    );
    expect(tile(second).selected, isTrue);
    expect(tile(seed.tabs[0].id).selected, isFalse);
  });

  testWidgets('Vorschau: Titel, erster Text, Ergebnis; Neustart behält sie', (
    tester,
  ) async {
    final services = inMemoryServices();
    final seed = await _seed(services, [
      ('alphabet_values', {'input': 'AB'}),
    ]);
    await pumpApp(tester, services: services);
    await _openSheet(tester);
    expect(
      find.descendant(of: _sheet, matching: find.text('AB')),
      findsOneWidget,
    );
    // Noch kein Lauf: keine Ergebniszeile (die Vorschau startet nie einen Lauf).
    expect(
      find.descendant(of: _sheet, matching: find.text('1 2 = 3')),
      findsNothing,
    );

    // Tab öffnen: der Lauf rechnet, `resultPreview` wird mitgespeichert.
    await tester.tap(find.byKey(ValueKey('tabs.${seed.tabs.single.id}')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    final raw = await services.storage.readString(
      'v1/tabs/${seed.tabs.single.id}',
    );
    expect((jsonDecode(raw!) as Map)['data']['resultPreview'], '1 2 = 3');

    // Neustart: Vorschau kommt aus dem gespeicherten Snapshot.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(PrototypeApp(services: services));
    await tester.pumpAndSettle();
    await _openSheet(tester);
    expect(
      find.descendant(of: _sheet, matching: find.text('1 2 = 3')),
      findsOneWidget,
    );
  });

  test('previewOf startet nie einen Lauf (keine Sitzung entsteht)', () async {
    final services = inMemoryServices();
    final controller = TabsController(
      services,
      sessionFactory: (_) => throw StateError('Vorschau darf nicht rechnen'),
    );
    controller.duplicate(await services.loadTool('rotation_rot13'), {
      'input': 'Hi',
    });
    final preview = controller.previewOf(
      controller.tabs.single,
      title: 'ROT-13',
    );
    expect(preview.title, 'ROT-13');
    expect(preview.subtitle, 'Hi');
    expect(controller.tabs.single.top.session, isNull);
  });

  testWidgets('Vorschau zeigt übersetzte Beschriftungen, keine Schlüssel', (
    tester,
  ) async {
    final services = inMemoryServices();
    final seed = await _seed(services, [
      ('rotation_rot13', {'input': 'Hi'}),
    ]);
    seed.setResultPreview(
      seed.tabs.single.id,
      'rotation_rot13.col_shift\trotation_rot13.col_text\n0\tHi',
    );
    await pumpApp(tester, services: services);
    await _openSheet(tester);
    final texts = tester
        .widgetList<Text>(
          find.descendant(of: _sheet, matching: find.byType(Text)),
        )
        .map((t) => t.data ?? '')
        .toList();
    expect(texts.any((t) => t.contains('Shift')), isTrue);
    expect(texts.any((t) => RegExp(r'[a-z_]+\.[a-z_]+').hasMatch(t)), isFalse);
  });

  testWidgets('„Neu“: Werkzeugliste im Auswahlmodus, Wahl legt Tab an', (
    tester,
  ) async {
    await pumpApp(tester);
    await _openSheet(tester);
    await tester.tap(find.byKey(const ValueKey('tabs.new')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tabs.picker')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tool.divide')).first);
    await tester.pumpAndSettle();
    final counter = find.byKey(const ValueKey('nav.tabs.counter'));
    // Tab angelegt und gezeigt (Leiste im Tool ausgeblendet, Zähler zählt 1).
    expect(find.byKey(const ValueKey('view.divide')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: counter, matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('„Neu“ abbrechen lässt alles unverändert', (tester) async {
    await pumpApp(tester);
    await _openSheet(tester);
    await tester.tap(find.byKey(const ValueKey('tabs.new')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final counter = find.byKey(const ValueKey('nav.tabs.counter'));
    expect(
      find.descendant(of: counter, matching: find.text('0')),
      findsOneWidget,
    );
  });

  testWidgets('„Alle schließen“ leert die Liste und den Speicher', (
    tester,
  ) async {
    final services = inMemoryServices();
    await _seed(services, [
      ('rotation_rot13', {'input': 'A'}),
      ('divide', {'numerator': 1, 'denominator': 2}),
    ]);
    await pumpApp(tester, services: services);
    await _openSheet(tester);
    await tester.tap(find.byKey(const ValueKey('tabs.close_all')));
    await tester.pumpAndSettle();
    expect(find.text('No tools open.'), findsOneWidget);
    expect(await services.storage.readStringList('v1/tabs/index'), isEmpty);
  });
}
