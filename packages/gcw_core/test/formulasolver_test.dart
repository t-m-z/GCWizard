import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/domain/formulas/formula_group.dart';
import 'package:gcw_core/domain/formulas/formula_solver.dart';
import 'package:gcw_core/domain/variables/variable_text.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Eine Gruppe als JSON; Bereiche beginnen mit `#`.
String json(List<Object> formulas, [Map<String, String> values = const {}]) =>
    jsonEncode({
      'name': 'Test',
      'formulas': [
        for (final formula in formulas)
          formula is String ? {'formula': formula} : formula,
      ],
      'values': [
        for (final MapEntry(:key, :value) in values.entries)
          value.startsWith('#')
              ? {'key': key, 'value': value.substring(1), 'type': 'interpolate'}
              : {'key': key, 'value': value},
      ],
    });

FormulaSolver solverFor(String input) =>
    FormulaSolver(readFormulaGroup(jsonDecode(input))!);

/// Alle Ergebnisse der letzten Formel; `!` steht vor nicht berechenbaren.
List<String> solve(String input) {
  final solver = solverFor(input);
  final last = solver.formulas.length - 1;
  return {
    for (final values in assignments(solver.ranges[last]))
      if (solver.solve(last, values) case (:final text, :final ok, values: _))
        ok ? text : '!$text',
  }.toList();
}

Future<SectionsOutput> run(String input) async =>
    await runOk('formulasolver', {'input': input}) as SectionsOutput;

List<Map<String, Object?>> formulasOf(SectionsOutput output) =>
    ((output.sections.first.output as CustomOutput).data['formulas']!
            as List<Object?>)
        .cast();

void main() {
  test('rechnet wie die alte App (COMP-014)', () {
    // Formeln und Ergebnisse aus den Tests der alten App. Hier weicht das
    // Ergebnis mit Absicht ab: Texte dürfen Klammern enthalten, und ein Wert,
    // der sich selbst nennt, wird einmal eingesetzt.
    const different = {
      'bww("AB)C")': {'6': true},
      'bww("AB cs(12) C")': {'31': true},
      '[A][B]': {'[len(A)]1': false},
      'len(ABC)': {"len(\"ABC'\"''BC')": false},
    };
    var count = 0;
    for (final line in File(
      'test/resources/formulas/old_app.jsonl',
    ).readAsLinesSync()) {
      final example = jsonDecode(line) as Map<String, Object?>;
      final solver = FormulaSolver(readFormulaGroup(example)!);
      final last = solver.formulas.length - 1;
      final actual = <String, bool>{};
      for (final values in assignments(solver.ranges[last])) {
        final (:text, :ok, values: _) = solver.solve(last, values);
        actual.putIfAbsent(text, () => ok);
      }
      final expected = {
        for (final result in example['results']! as List<Object?>)
          if (result case [final String text, final bool ok]) text: ok,
      };
      if (different[solver.formulas.last.text] case final other?
          when '$actual' != '$expected') {
        expect(actual, other);
        continue;
      }
      expect(actual, expected, reason: line);
      count++;
    }
    expect(count, 223);
  });

  group('Werte', () {
    test('mit Rechenzeichen zählen als Ganzes', () {
      expect(solve(json(['2*A'], {'A': '1+2'})), ['6']);
      expect(solve(json(['12/A'], {'A': '6:2'})), ['4']);
      expect(solve(json(['A^2'], {'A': '-5'})), ['25']);
    });

    test('dürfen einander nennen, auch im Kreis', () {
      expect(solve(json(['C'], {'A': '2', 'B': 'A+1', 'C': 'B*B'})), ['9']);
      expect(solve(json(['A'], {'A': 'B', 'B': 'A'})), ['!A']);
      final bomb = {
        for (var i = 0; i < 25; i++)
          String.fromCharCode(65 + i): List.filled(
            4,
            String.fromCharCode(66 + i),
          ).join('+'),
      };
      expect(solve(json(['A'], bomb)).single, startsWith('!'));
    });

    test('Der längste Name gilt', () {
      expect(solve(json(['AB'], {'A': '1', 'B': '2', 'AB': '7'})), ['7']);
      expect(solve(json(['AB'], {'A': '1', 'AB': '#7,8'})), ['7', '8']);
    });

    test('Unbrauchbare zählen nicht', () {
      expect(solve(json(['10'], {'1': '5'})), ['10']);
      expect(solve(json(['A'], {'A': '#abc'})), ['!A']);
      expect(solve(json(['A'], {'A': ' '})), ['!A']);
    });
  });

  group('Verweise', () {
    const first = {'name': 'Quer Summe', 'formula': 'cs(12)'};
    test('gehen auf Nummer oder Namen früherer Formeln', () {
      expect(solve(json([first, '{1}*2'])), ['6']);
      expect(solve(json([first, '{quersumme}*2'])), ['6']);
      expect(solve(json([first, 'N 52 {1}.[{1}]'])), ['N 52 3.3']);
    });

    test('auf spätere Formeln gelten nicht', () {
      expect(solve(json(['{quer}', '{quer}*2'])), ['!{quer}*2']);
    });

    test('auf negative Ergebnisse zählen als Ganzes', () {
      expect(solve(json(['3-8', '{1}^2'])), ['25']);
      expect(solve(json(['3-8', 'x {1} [1]'])), ['x -5 1']);
    });

    test('rechnen mit demselben Wert eines Bereichs', () {
      expect(solve(json(['A*10', '[A] {1}'], {'A': '#1-3'})), [
        '1 10',
        '2 20',
        '3 30',
      ]);
    });

    test('auf Fehler sind Fehler', () {
      expect(solve(json(['A+', '{1}*2'])), ['!(A+)*2']);
    });
  });

  test('Ohne Klammern zählt jede Zeile für sich', () {
    expect(solve(json(['A+1\n\nA+2'], {'A': '1'})), ['2\n\n3']);
  });

  test('Farben der Teile', () {
    String spans(String formula) => [
      for (final (:text, :kind) in formulaSpans(
        formula,
        ['A'],
        references: {'1'},
      ))
        '$text:${kind.name}',
    ].join('|');
    expect(
      spans('N 5 [A*12.5]'),
      'N 5 :text|[:operator|A:variable|*:operator|12.5:number|]:operator',
    );
    expect(
      spans('sin(a)+e^2'),
      'sin:name|(:operator|a:variable|)+:operator|e:name|^:operator|2:number',
    );
    expect(spans('(Q+{ 1 }'), '(Q:error|+:operator|{ 1 }:variable');
    expect(spans('len("Q)")'), 'len:name|(:operator|"Q)":text|):operator');
  });

  group('Tool', () {
    test('Ergebnisse, Koordinaten und Karte', () async {
      final output = await run(
        json(
          [
            {'name': 'Final', 'formula': 'N 52° [A].[B] E 13° 4.[A*B]'},
            'A+Q',
          ],
          {'A': '12', 'B': '42'},
        ),
      );
      expect(output.copy, 'N 52° 12.042 E 13° 4.504');
      expect(output.display, contains('1 Final: N 52° 12.042 E 13° 4.504'));
      expect(output.display, contains('2: ?'));
      final map = output.sections.last.output as MapOutput;
      final point = map.scene.points.single;
      expect(point.number, 1);
      expect(point.coordinate.latitude, closeTo(52 + 12.042 / 60, 1e-9));
    });

    test('Nullen lassen sich abschalten', () async {
      final output = await run(
        json([
          {'formula': 'N 52° 12.[40+2] E 13° 4.504', 'dmmLeadZeros': false},
        ]),
      );
      expect(output.copy, 'N 52° 12.42 E 13° 4.504');
    });

    test('Mehrere Werte', () async {
      final output = await run(
        json(['A+B', 'A*A*A', '5'], {'A': '#1-3', 'B': '#10-90#10', 'C': '9'}),
      );
      final [sum, cube, plain] = formulasOf(output);
      expect(sum['count'], 27);
      expect(cube['count'], 3);
      expect((cube['results']! as List<Object?>).last, {
        'text': '27',
        'ok': true,
        'values': {'A': 3},
      });
      expect(cube['variable'], {'coordinate': 'A*A*A', 'variables': 'A = 1-3'});
      expect(plain['variable'], isNull);
      expect(output.display, contains('2: 27 (A = 3)'));
    });

    test('Zu viele Werte rechnet die Variable Koordinate', () async {
      final output = await run(
        json(['N 52 [C].[A] E 7 1.[{2}]', '3'], {'A': '#0-999', 'C': 'cs(5)'}),
      );
      final formula = formulasOf(output).first;
      expect(formula['count'], isNull);
      expect(formula['variable'], {
        'coordinate': 'N 52 [cs(5)].[A] E 7 1.[{2}]',
        'variables': 'A = 0-999',
      });
      expect(output.copy, '3');
    });

    test('Kaputte Eingabe', () async {
      for (final input in ['x', '[]', '{}', '{"name":"a"}']) {
        final error = await runErr('formulasolver', {'input': input});
        expect(error.code, 'error_formulasolver_input');
      }
    });

    test('Leere Gruppe', () async {
      final output = await run('{"name":"a","formulas":[],"values":[]}');
      expect(output.copy, isNull);
    });
  });
}
