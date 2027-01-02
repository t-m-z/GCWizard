// UI-Kit-Bausteine: GcwTextInput (Kontextmenü, Zwischenablage), GcwChoice
// (auto-Regel), GcwResult/GcwTable (Abschnitte, Sortieren). UI-027, STATE-039.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/ui_kit/gcw_choice.dart';
import 'package:gcw_app/src/ui_kit/gcw_grouped_list.dart';
import 'package:gcw_app/src/ui_kit/gcw_table.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  group('GcwChoice auto-Regel', () {
    const style = TextStyle(fontSize: 14);
    test('2 kurze Labels in breiter Zeile → Segmente', () {
      expect(
        resolveChoiceStyle(
          labels: ['Encode', 'Decode'],
          maxWidth: 400,
          style: style,
          scaler: TextScaler.noScaling,
        ),
        GcwChoiceStyle.segmented,
      );
    });
    test('große Schrift → Auswahlfeld (Label passt nicht mehr)', () {
      expect(
        resolveChoiceStyle(
          labels: ['n-th number', 'Find value'],
          maxWidth: 300,
          style: style,
          scaler: const TextScaler.linear(3),
        ),
        GcwChoiceStyle.picker,
      );
    });
    test('5 Optionen → Auswahlfeld', () {
      expect(
        resolveChoiceStyle(
          labels: ['a', 'b', 'c', 'd', 'e'],
          maxWidth: 800,
          style: style,
          scaler: TextScaler.noScaling,
        ),
        GcwChoiceStyle.picker,
      );
    });
  });

  testWidgets('Auswahlfeld zeigt nach einem Sprachwechsel den neuen Text', (
    tester,
  ) async {
    Future<void> pump(List<String> labels) => tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: GcwChoice<int>(
            label: 'x',
            style: GcwChoiceStyle.picker,
            options: [for (final (i, l) in labels.indexed) (i, l)],
            value: 1,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    String shown() =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.text;
    await pump(['none', 'clockwise']);
    expect(shown(), 'clockwise');
    await pump(['keine', 'im Uhrzeigersinn']);
    expect(shown(), 'im Uhrzeigersinn');
  });

  test('sortRows: numerisch, stabil, absteigend', () {
    final rows = [
      ['10', 'b'],
      ['2', 'a'],
      ['2', 'c'],
    ];
    expect(sortRows(rows, 0, GcwSortDirection.ascending), [
      ['2', 'a'],
      ['2', 'c'],
      ['10', 'b'],
    ]);
    expect(sortRows(rows, 1, GcwSortDirection.descending).first, ['2', 'c']);
  });

  test('sortRows: Umlaute und Akzente beim Grundbuchstaben', () {
    final rows = [
      for (final name in ['Zypern', 'Österreich', 'Oman', 'Ägypten', 'Åland'])
        [name],
    ];
    expect(sortRows(rows, 0, GcwSortDirection.ascending).map((r) => r.single), [
      'Ägypten',
      'Åland',
      'Österreich', // Umlaute zählen wie in der Suche: ö = oe
      'Oman',
      'Zypern',
    ]);
  });

  test('letterOf: Umlaute zählen als Grundbuchstabe, Rest unter #', () {
    expect(letterOf('Ägyptisch'), 'A');
    expect(letterOf('rot-13'), 'R');
    expect(letterOf('1337'), '#');
    expect(letterOf(''), '#');
  });

  // Q-23: Die Leiste muss auch zu Gruppen springen, deren Kopf noch nicht
  // gebaut ist. 800 Einträge wie der volle Katalog; einmal gleich hohe,
  // einmal ungleich hohe Zeilen (große Schrift, umbrechende Titel).
  for (final uneven in [false, true]) {
    testWidgets('Buchstabenleiste springt bei 800 Einträgen (uneven: $uneven)', (
      tester,
    ) async {
      setSurface(tester, const Size(400, 800));
      final items = [
        for (var i = 0; i < 800; i++)
          '${String.fromCharCode(65 + i * 26 ~/ 800)}${i.toString().padLeft(3, '0')}',
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GcwGroupedList<String>(
              items: items,
              titleOf: (s) => s,
              itemBuilder: (_, s) => SizedBox(
                height: uneven && s.hashCode.isEven ? 120 : 56,
                child: Text(s),
              ),
            ),
          ),
        ),
      );
      for (final letter in ['Z', 'M', 'B']) {
        await tester.tap(
          find.byKey(ValueKey('gcw_grouped_list.letter.$letter')),
        );
        await tester.pumpAndSettle();
        final first = items.firstWhere((s) => s.startsWith(letter));
        expect(find.text(first).hitTestable(), findsOneWidget, reason: letter);
      }
    });
  }

  test('Spalten: der Reihe nach und möglichst gleich lang', () {
    expect(columnStarts([5, 5, 5, 5, 5, 5], 3), [0, 2, 4]);
    expect(columnStarts([20, 1, 1, 1], 3), [0, 1]);
    expect(columnStarts([3, 4], 1), [0]);
    expect(columnStarts([], 3), isEmpty);
  });

  // Breit: Leiste oben, drei Spalten, jeder Sprung landet richtig (ui:APP-96).
  testWidgets('A–Z-Leiste springt in alle Spalten', (tester) async {
    setSurface(tester, const Size(1400, 800));
    final items = [
      for (var i = 0; i < 800; i++)
        '${String.fromCharCode(65 + i * 25 ~/ 800)}${i.toString().padLeft(3, '0')}',
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GcwGroupedList<String>(
            items: items,
            titleOf: (s) => s,
            itemBuilder: (_, s) =>
                SizedBox(height: s.hashCode.isEven ? 120 : 56, child: Text(s)),
          ),
        ),
      ),
    );
    expect(tester.widgetList(find.byType(SliverCrossAxisExpanded)).length, 3);
    // Nur sichtbare Zeilen sind gebaut.
    expect(
      find.textContaining(RegExp(r'^[A-Z]\d')).evaluate().length,
      lessThan(120),
    );
    InkWell letter(String l) =>
        tester.widget(find.byKey(ValueKey('gcw_grouped_list.letter.$l')));
    expect(letter('Z').onTap, isNull);
    expect(letter('#').onTap, isNull);
    for (final l in ['Y', 'M', 'B', 'K']) {
      await tester.tap(find.byKey(ValueKey('gcw_grouped_list.letter.$l')));
      await tester.pumpAndSettle();
      final first = items.firstWhere((s) => s.startsWith(l));
      expect(find.text(first).hitTestable(), findsOneWidget, reason: l);
    }
  });

  testWidgets('ROT-13: zweite Ausgabe ist eine sortierbare Tabelle', (
    tester,
  ) async {
    await pumpTool(tester, 'rotation_rot13', values: {'input': 'ab'});
    await run(tester);
    expect(find.text('All rotations'), findsOneWidget);
    expect(find.byKey(const ValueKey('gcw_table')), findsOneWidget);
    // Spalte „Text“ zweimal antippen → absteigend: „zа“-Rotation zuerst.
    await tester.tap(find.byKey(const ValueKey('gcw_table.sort.1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('gcw_table.sort.1')));
    await tester.pump();
    final first = tester.widget<SelectableText>(
      find
          .descendant(
            of: find.byKey(const ValueKey('gcw_table')),
            matching: find.byType(SelectableText),
          )
          .at(1),
    );
    expect(first.data, 'za'); // Verschiebung 25
  });

  testWidgets('Kopieren füllt die App-Zwischenablage, Kontextmenü fügt ein', (
    tester,
  ) async {
    final services = inMemoryServices();
    // Systemzwischenablage im Test simulieren.
    String? system;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          system = (call.arguments as Map)['text'] as String?;
        }
        if (call.method == 'Clipboard.getData') return {'text': system};
        return null;
      },
    );
    await pumpTool(
      tester,
      'rotation_rot13',
      values: {'input': 'abc'},
      services: services,
    );
    await run(tester);
    await tester.tap(find.byKey(const ValueKey('gcw_copy')).first);
    await tester.pumpAndSettle();
    expect((await services.clipboard.load()).first.text, 'nop');

    // Kontextmenü des Eingabefelds: Eintrag „Zwischenablage…“ (UI-027).
    final field = find.descendant(
      of: find.byKey(const ValueKey('field:input')),
      matching: find.byType(EditableText),
    );
    // Feld fokussieren, Text markieren, dann das Kontextmenü öffnen
    // (entspricht Langdruck/Rechtsklick).
    await tester.tap(field);
    await tester.pump();
    final state = tester.state<EditableTextState>(field);
    state.selectAll(SelectionChangedCause.longPress);
    await tester.pump();
    state.showToolbar();
    await tester.pumpAndSettle();
    expect(find.text('Clipboard…'), findsOneWidget);
    await tester.tap(find.text('Clipboard…'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gcw_clipboard_sheet')), findsOneWidget);
    await tester.tap(find.text('nop').last);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(field).controller.text, contains('nop'));
  });

  group('Einfügen aus der Systemzwischenablage', () {
    final inputField = find.descendant(
      of: find.byKey(const ValueKey('field:input')),
      matching: find.byType(EditableText),
    );

    /// Simuliert die Systemzwischenablage (Lesen, Schreiben, `hasStrings`).
    void fakeSystem(WidgetTester tester, String text) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          switch (call.method) {
            case 'Clipboard.getData':
              return {'text': text};
            case 'Clipboard.hasStrings':
              return {'value': true};
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    testWidgets('Einfügen-Knopf speichert den Wert in der App-Zwischenablage', (
      tester,
    ) async {
      final services = inMemoryServices();
      fakeSystem(tester, 'von draußen');
      await pumpTool(tester, 'rotation_rot13', services: services);
      await tester.tap(find.byKey(const ValueKey('gcw_paste')).first);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(inputField).controller.text,
        'von draußen',
      );
      expect((await services.clipboard.load()).map((e) => e.text), [
        'von draußen',
      ]);
    });

    for (final (name, secondary, platform) in [
      ('Langdruck', false, TargetPlatform.android),
      ('Rechtsklick', true, TargetPlatform.linux),
    ]) {
      testWidgets('Kontextmenü per $name: Plattform-Einträge + „Clipboard…“, '
          'Einfügen speichert, Auswahl fügt ein', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final services = inMemoryServices();
        await services.clipboard.add('gemerkt');
        fakeSystem(tester, 'systemwert');
        await pumpTool(
          tester,
          'rotation_rot13',
          values: {'input': 'abc'},
          services: services,
        );
        final center = tester.getCenter(inputField);
        if (secondary) {
          await tester.tapAt(center, buttons: kSecondaryButton);
        } else {
          await tester.longPressAt(center);
        }
        await tester.pumpAndSettle();
        // Plattform-Einträge bleiben, „Clipboard…“ kommt dazu.
        expect(find.text('Paste'), findsOneWidget);
        expect(find.text('Clipboard…'), findsOneWidget);

        // „Einfügen“ der Plattform: Wert landet in der App-Zwischenablage.
        await tester.tap(find.text('Paste'));
        await tester.pumpAndSettle();
        expect((await services.clipboard.load()).first.text, 'systemwert');
        expect(
          tester.widget<EditableText>(inputField).controller.text,
          contains('systemwert'),
        );

        // Gespeicherten Eintrag über „Clipboard…“ einfügen.
        if (secondary) {
          await tester.tapAt(center, buttons: kSecondaryButton);
        } else {
          await tester.longPressAt(center);
        }
        await tester.pumpAndSettle();
        await tester.tap(find.text('Clipboard…'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('gemerkt'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(inputField).controller.text,
          contains('gemerkt'),
        );
      });
    }
  });

  testWidgets('schmale Tabelle: lange erste Spalte lässt den Werten Platz', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 300,
            child: Material(
              child: GcwTable(
                columns: const [GcwTableColumn('n'), GcwTableColumn('Wert')],
                rows: [
                  ['Alternierende Quersumme des Produkts', '1234'],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final table = tester.getRect(find.byType(GcwTable));
    final value = tester.getRect(find.text('1234'));
    expect(value.left - table.left, lessThanOrEqualTo(170));
    expect(tester.takeException(), isNull);
  });

  for (final count in [1, GcwTable.virtualFrom]) {
    testWidgets('Tabelle: Bild zur ersten Spalte, $count Zeilen', (
      tester,
    ) async {
      final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
        '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: GcwTable(
                columns: const [
                  GcwTableColumn('Symbol'),
                  GcwTableColumn('Bedeutung'),
                ],
                rows: [
                  for (var i = 0; i < count; i++) ['$i', 'Text $i'],
                ],
                images: {'0': png},
              ),
            ),
          ),
        ),
      );
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Text 0'), findsOneWidget);
    });
  }

  testWidgets('Farbspalte: neben dem Farbwert steht die Farbe', (tester) async {
    for (final count in [2, 200]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: GcwTable(
                columns: const [
                  GcwTableColumn('Farbe'),
                  GcwTableColumn('Wert', color: true),
                ],
                rows: [
                  ['Rot', '#FF0000'],
                  for (var i = 1; i < count; i++) ['$i', 'keine'],
                ],
              ),
            ),
          ),
        ),
      );
      final swatch = find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).color == const Color(0xFFFF0000),
      );
      expect(swatch, findsOneWidget, reason: '$count Zeilen');
    }
  });

  testWidgets('lange Tabelle baut nur sichtbare Zeilen und sortiert', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: GcwTable(
              columns: const [GcwTableColumn('n'), GcwTableColumn('Zahl')],
              rows: [
                for (var i = 1; i <= 5000; i++) ['$i', '${i * i}'],
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('4'), findsWidgets);
    expect(find.text('5000'), findsNothing);
    // zweimal tippen = absteigend
    await tester.tap(find.byKey(const ValueKey('gcw_table.sort.0')));
    await tester.tap(find.byKey(const ValueKey('gcw_table.sort.0')));
    await tester.pump();
    expect(find.text('5000'), findsOneWidget);
    expect(find.text('25000000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
