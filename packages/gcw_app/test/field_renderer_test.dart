// UI-Tests je Tool und je Feldart (Q2, TEST-005, UI-023).
//
// Teil 1 prüft **jedes** Tool automatisch: Seite baut, jedes Feld hat sein
// Widget. Ein neues Tool ist damit ohne eine Zeile Testcode abgedeckt; ein
// Flutter-Update, das ein zentrales Widget bricht, fällt hier auf.
// Teil 2 zeigt je Tool einen fachlichen UI-Test (Szenario 12).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/ui_kit/gcw_painter.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

void main() {
  group('jedes Tool rendert jedes Feld', () {
    for (final entry in toolEntries) {
      testWidgets(entry.id, (tester) async {
        final body = entry.definition.body;
        final seen = <FieldSpec>{};
        // Mit den Startwerten und einmal mit jeder Auswahl, die Felder zeigt.
        for (final choice in [
          const <String, Object>{},
          for (final field in body.fields)
            if (field.when case ShowWhen(field: final id, :final values))
              {id: values.first},
        ]) {
          final fields = body.fields.where((f) => f.activeIn('encode'));
          if (choice.isNotEmpty && seen.containsAll(fields)) break;
          await tester.pumpWidget(const SizedBox());
          await pumpTool(
            tester,
            entry.id,
            // Familien: gleich das erste Mitglied öffnen, damit Felder sichtbar sind.
            values: {
              if (body is FamilyBody) memberKey: body.members.first.id,
              // Nur zu sehen, wenn nicht mit WGS84 gerechnet wird.
              if (body.fields.contains(ellipsoidField))
                ellipsoidField.id: 'Bessel 1841',
              // Zeigt Felder erst, wenn das Skript sie benutzt; dieses braucht alle.
              if (entry.id == 'gcwizard_script')
                'script': 'INPUT A\nOPENFILE\nPRINT GETLAT(), DATE(), RND(1)',
              ...choice,
            },
          );
          expect(tester.takeException(), isNull);
          // Felder nur der anderen Richtung sind nicht zu sehen.
          for (final field in fields) {
            final shown = switch (field.when) {
              null => true,
              ShowWhen(field: final id, :final values) => values.contains(
                choice[id] ??
                    body.fields.firstWhere((f) => f.id == id).defaultValue,
              ),
            };
            if (shown) seen.add(field);
            final key = 'field:${field.id}';
            expect(
              find.byWidgetPredicate(
                (w) => switch (w.key) {
                  ValueKey(:final String value) =>
                    value == key || value.startsWith('$key.'),
                  _ => false,
                },
              ),
              shown ? findsWidgets : findsNothing,
              reason: '${entry.id}: ${field.id} bei $choice',
            );
          }
        }
        expect(
          seen,
          containsAll(body.fields.where((f) => f.activeIn('encode'))),
        );
      });
    }
  });

  group('fachliche UI-Tests', () {
    testWidgets('ROT-13: Decode über den Umschalter (T5)', (tester) async {
      await pumpTool(tester, 'rotation_rot13');
      await tester.tap(find.text('Decode'));
      await tester.pumpAndSettle();
      await enter(tester, 'input', 'nop');
      await run(tester);
      // Erste Ausgabe; „abc“ steht zusätzlich in der Rotationstabelle.
      final result = tester.widget<SelectableText>(
        find.byKey(const ValueKey('result')).first,
      );
      expect(result.data, 'abc');
    });

    testWidgets('Base64: Eingabe → Ausgabe', (tester) async {
      await pumpTool(tester, 'base64');
      await enter(tester, 'input', 'abc');
      await run(tester);
      expect(find.text('YWJj'), findsOneWidget);
    });

    testWidgets('Fehler markiert das Feld (ERR-006)', (tester) async {
      await pumpTool(tester, 'kaprekar');
      await enter(tester, 'number', '1111');
      await run(tester);
      // Einmal im Ergebnisbereich, einmal als Fehlertext am Feld.
      expect(
        find.text('At least two digits must be different.'),
        findsNWidgets(2),
      );
    });

    testWidgets('Zahlenfolge: Zahl finden (T4)', (tester) async {
      await pumpTool(
        tester,
        'numbersequence_check',
        values: {'member': 'fibonacci'},
      );
      await enter(tester, 'number', '55');
      await run(tester);
      expect(find.text('11'), findsOneWidget);
      expect(find.text('Position in the sequence'), findsOneWidget);
    });

    testWidgets('Zahlenfolge: Fehler nennt die Grenze', (tester) async {
      await pumpTool(
        tester,
        'numbersequence_nth',
        values: {'member': 'fermat'},
      );
      await enter(tester, 'position', '19');
      await run(tester);
      expect(
        find.text('For this sequence, positions up to 18 are available.'),
        findsWidgets,
      );
    });

    testWidgets('Zahlenfolge: 1,5 als Position → Ganzzahl-Fehler', (
      tester,
    ) async {
      await pumpTool(
        tester,
        'numbersequence_nth',
        values: {'member': 'primes'},
      );
      await enter(tester, 'position', '1,5');
      await run(tester);
      expect(find.text('Please enter a whole number.'), findsWidgets);
    });

    testWidgets('Einheiten: Kategorie wechseln setzt Einheiten neu', (
      tester,
    ) async {
      await pumpTool(tester, 'unit_converter');
      await choose(tester, 'category', 'Temperature');
      await enter(tester, 'value', '100');
      await choose(tester, 'to', 'Degree Fahrenheit (°F)');
      await run(tester);
      expect(find.text('212'), findsOneWidget);
    });

    testWidgets('Konstanten: Auswahl zeigt Wert', (tester) async {
      await pumpTool(tester, 'constants');
      await choose(tester, 'constant', 'Speed of light');
      await run(tester);
      expect(find.text('299 792 458'), findsOneWidget);
    });

    testWidgets('Buchstabenwerte: deutsches Alphabet', (tester) async {
      await pumpTool(tester, 'alphabet_values');
      await choose(tester, 'alphabet', 'German (A–Z, Ä, Ö, Ü, ß)');
      await enter(tester, 'input', 'ÄB');
      await run(tester);
      expect(find.text('27 2'), findsOneWidget);
    });

    testWidgets('Mehrfachauswahl: Abgewähltes zählt nicht mit', (tester) async {
      await pumpTool(tester, 'textanalysis');
      final box = find.byKey(const ValueKey('field:groups.digits'));
      expect(tester.widget<CheckboxListTile>(box).value, isTrue);
      await tester.tap(box);
      await tester.pumpAndSettle();
      expect(tester.widget<CheckboxListTile>(box).value, isFalse);
      final other = find.byKey(const ValueKey('field:groups.letters'));
      expect(tester.widget<CheckboxListTile>(other).value, isTrue);
    });

    testWidgets('Koordinaten: gespeicherter Wert füllt die Teilfelder', (
      tester,
    ) async {
      await pumpTool(
        tester,
        'coordinate_format',
        values: {'format': 'coords_dmm', 'input': 'N 50 01.234 E 008 12.345'},
      );
      final latDeg = find.byKey(const ValueKey('field:input.latDeg'));
      expect(tester.widget<TextField>(latDeg).controller!.text, '50');
      await run(tester);
      expect(find.text("N 50° 01.234'\nE 008° 12.345'"), findsOneWidget);
    });

    testWidgets('Klappentelegraf: Zeichen antippen, weiter, löschen', (
      tester,
    ) async {
      await pumpTool(tester, 'telegraph_murray', values: {'mode': 'decode'});
      final field = find.byKey(const ValueKey('field:segments'));
      String text() => tester
          .widget<EditableText>(
            find.descendant(of: field, matching: find.byType(EditableText)),
          )
          .controller
          .text;
      Future<void> tapShutter(double x, double y) async {
        final box = tester.getRect(find.byType(GcwPainter).first);
        // Entwurfsmaße der Zeichnung: 80 x 90.
        await tester.tapAt(
          box.topLeft + Offset(x / 80 * box.width, y / 90 * box.height),
        );
        await tester.pumpAndSettle();
      }

      await tapShutter(20, 15);
      expect(text(), '1');
      await tester.tap(find.byKey(const ValueKey('display.next')));
      await tester.pumpAndSettle();
      await tapShutter(60, 75);
      await tapShutter(20, 45);
      expect(text(), '1 36');
      await run(tester);
      expect(find.byKey(const ValueKey('result')), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('display.remove')));
      await tester.pumpAndSettle();
      expect(text(), '1 ');
      await tester.tap(find.byKey(const ValueKey('display.clear')));
      await tester.pumpAndSettle();
      expect(text(), '');
    });

    String segments(WidgetTester tester) => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(const ValueKey('field:segments')),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;
    Future<void> tapAt(WidgetTester tester, double x, double y) async {
      final box = tester.getRect(find.byType(GcwPainter).first);
      await tester.tapAt(box.topLeft + Offset(x * box.width, y * box.height));
      await tester.pumpAndSettle();
    }

    testWidgets('Braille: Punkte antippen', (tester) async {
      await pumpTool(tester, 'braille', values: {'mode': 'decode'});
      // Punkt 1 und Punkt 5; die Nummern liegen über den Punkten.
      await tapAt(tester, 15 / 60, 15 / 90);
      await tapAt(tester, 45 / 60, 45 / 90);
      expect(segments(tester), '15');
    });

    testWidgets('Noten: Note und Kreuz antippen', (tester) async {
      await pumpTool(tester, 'music_notes', values: {'mode': 'decode'});
      // C4 auf der ersten Hilfslinie.
      await tapAt(tester, 370 / 400, (25 + 20 * 15) / 455);
      expect(segments(tester), 'C4');
      await tapAt(tester, 125 / 400, (25 + 11 * 15) / 455);
      expect(segments(tester), 'C#4');
    });

    testWidgets('Spielbrett: Kästchen und Ziffer antippen', (tester) async {
      await pumpTool(tester, 'sudokusolver');
      await tapAt(tester, 2.5 / 9, 1.5 / 9);
      await tester.tap(find.byKey(const ValueKey('board.7')));
      await tester.pumpAndSettle();
      String text() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const ValueKey('field:board')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;
      expect(text().split('\n')[1], '..7......');
      await tester.tap(find.byKey(const ValueKey('board.erase')));
      await tester.pumpAndSettle();
      expect(text(), '');
    });

    testWidgets(
      'Öffnen ohne Eingabe: kein Fehler trotz voreingestellter Zahlen',
      (tester) async {
        await pumpTool(tester, 'tupper_formula', values: {'mode': 'decode'});
        expect(find.textContaining('whole number'), findsNothing);
        await enter(tester, 'k', 'x');
        await run(tester);
        expect(find.textContaining('whole number'), findsWidgets);
      },
    );

    testWidgets('Raster: Antippen schaltet ein Kästchen um', (tester) async {
      await pumpTool(tester, 'gameoflife', values: {'mode': 'decode'});
      String text() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const ValueKey('field:board')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;
      await tapAt(tester, 2.5 / 12, 1.5 / 12);
      expect(text().split('\n')[1], '..#.........');
      await tapAt(tester, 2.5 / 12, 1.5 / 12);
      expect(text(), '');
    });

    testWidgets('Langsames Tool (manual): Knopf, schneller Lauf ohne Balken', (
      tester,
    ) async {
      await pumpTool(
        tester,
        'numbersequence_range',
        values: {'member': 'primes'},
      );
      // `manual` von Anfang an: Knopf da, nichts gerechnet (RUN-022).
      expect(find.byKey(const ValueKey('run')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('No result yet.'), findsOneWidget);
      await run(tester);
      // Ein Lauf unter 500 ms zeigt nie Fortschritt (RUN-013).
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('No result yet.'), findsNothing);
    });
    // Fortschritt, Abbrechen und Zeitverhalten: `run_area_test.dart` (Fake).
  });
}
