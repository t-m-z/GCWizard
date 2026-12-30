// Buchstabenwerte mit eigenem Alphabet und die Angabe `savedInputs`.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Das Ergebnis ohne die Tabellen mit den Summen.
Future<String> _result(Map<String, Object?> values) async =>
    switch (await runOk('alphabet_values', values)) {
      SectionsOutput(:final sections) => sections.first.output.display,
      final output => output.display,
    };

Future<String> _values(String input, String alphabet) => _result({
  'input': input,
  'alphabet': 'custom',
  'custom_alphabet': alphabet,
});

Future<String> _error(String alphabet) async => (await runErr(
  'alphabet_values',
  {'input': 'A', 'alphabet': 'custom', 'custom_alphabet': alphabet},
)).code;

/// Eine Zeile aus den Tabellen mit den Summen.
Future<Object?> _total(String label, Map<String, Object?> values) async {
  final output = await runOk('alphabet_values', values) as SectionsOutput;
  return [
    for (final section in output.sections)
      if (section.output case TableOutput(:final rows))
        for (final row in rows)
          if (row.first == label) row.last,
  ].single;
}

void main() {
  test('Buchstaben ohne Werte zählen ab 1', () async {
    expect(await _values('cab', 'XAB C'), '4 2 3');
  });

  test('Zeichenfolgen, mehrere Werte, ß', () async {
    const alphabet = 'S = 1\nC=2\nH: 3\nsch = 40\n\nÄ = 1, 5\nß = 7+7\n== 9';
    // Die längste Folge zählt, ein Rest wird einzeln gelesen.
    expect(await _values('Schsc', alphabet), '40 1 2');
    expect(await _values('äß =', alphabet), '1 5 7 7 □ 9');
    expect(await _values('S?😀 S', alphabet), '1 □ □ □ 1');
  });

  test('Fehler im eigenen Alphabet', () async {
    expect(await _error(' \n'), 'error_field_missing');
    expect(await _error('A = 1\nB = x'), 'error_letter_syntax');
    expect(await _error('A = 1\nB'), 'error_letter_syntax');
    expect(await _error('A = 1\na = 2'), 'error_letter_twice');
    expect(await _error('ABA'), 'error_letter_twice');
  });

  test('Ohne „custom“ bleibt das Feld unbeachtet', () async {
    expect(await _result({'input': 'A', 'custom_alphabet': '???'}), '1');
  });

  test('Ziffern zählen mit ihrem Wert, auch neben Leerzeichen', () async {
    expect(await _result({'input': 'Hallo 07'}), '8 1 12 12 15 □ 0 7');
    expect(await _result({'input': ''}), '');
    expect(await _values('12', '1 = 10'), '10 2');
  });

  // Werte aus der alten App, außer Griechisch mit Akzenten: Dort fehlt die 28.
  test('Alle Alphabete der alten App', () async {
    for (final (alphabet, input, expected) in [
      ('az', 'Zß', '26 □'),
      ('de', 'ÄÖÜß', '27 28 29 30'),
      ('de_ae', 'ÄÖÜß', '1 5 15 5 21 5 19 19'),
      ('de_sum', 'ÄÖÜß', '6 20 26 38'),
      ('da', 'zæøå', '26 27 28 29'),
      ('en', 'naïve', '14 1 9 22 5'),
      ('fr', 'çœÿ', '3 15 5 25'),
      ('fr_sum', 'æœ', '6 20'),
      ('pl', 'żółw', '32 21 16 28'),
      ('es_ch', 'chllcñ', '4 14 3 17'),
      ('es', 'chñz', '3 8 15 27'),
      ('el', 'ως', '24 18'),
      ('el_accents', 'φχψώ', '27 28 29 31'),
      ('ru', 'ёя', '7 33'),
    ]) {
      expect(
        await _result({'input': input, 'alphabet': alphabet}),
        expected,
        reason: alphabet,
      );
    }
    expect(alphabets, hasLength(14));
  });

  test('Werte zu Buchstaben', () async {
    Future<String> decode(
      String input, [
      Map<String, Object?> more = const {},
    ]) => _result({'input': input, 'mode': 'decode', ...more});
    expect(await decode('8-5-12,12 15'), 'HELLO');
    expect(await decode('1 0 27 99999999999999999999'), 'A□□□');
    expect(await decode('abc'), '');
    expect(await decode('4 14', {'alphabet': 'es_ch'}), 'CHLL');
    // Bei gleichen Werten zählt der erste Buchstabe.
    expect(await decode('9', {'alphabet': 'en'}), 'I');
  });

  test('Versatz und rückwärts, hin und zurück', () async {
    expect(await _result({'input': 'AZ', 'offset': 10}), '11 36');
    expect(await _result({'input': 'AZ', 'reverse': true}), '26 1');
    // Bei mehreren Werten bleibt die Reihe der Werte stehen.
    expect(
      await _result({'input': 'Aß', 'alphabet': 'de_ae', 'reverse': true}),
      '19 19 1',
    );
    const settings = {'offset': -5, 'reverse': true};
    expect(await _result({'input': 'XYZ', ...settings}), '-2 -3 -4');
    expect(
      await _result({'input': '-2 -3,-4', 'mode': 'decode', ...settings}),
      'XYZ',
    );
    expect(
      await _result({'input': '8-5-12', 'mode': 'decode', 'offset': -5}),
      'MJQ',
    );
  });

  test('Summen für den ganzen Text oder je Wortgruppe', () async {
    const sum = 'crosstotals.sum_word_value';
    expect(await _total(sum, {'input': 'HALLO'}), '48');
    const text = {'input': 'AB, CD', 'calculation': 'groups'};
    expect(await _total(sum, text), '3 7');
    expect(await _total('crosstotals.count_letters', text), '2 2');
    expect(await _total(sum, {'input': '1 2 3', 'mode': 'decode'}), '6');
  });

  test('Das Multitool kennt dieselben Alphabete', () {
    final member = multiToolMembers.firstWhere(
      (m) => m.choice.id == 'alphabet_values',
    );
    final kind = member.options.single.kind as ChoiceFieldKind;
    expect(
      [for (final option in kind.options) (option.id, option.labelKey)],
      [for (final alphabet in alphabets) (alphabet.key, alphabet.labelKey)],
    );
  });

  test('savedInputs nennt nur eigene Felder und gültige Werte', () {
    final tools = [
      for (final tool in toolDefinitions)
        if (tool.savedInputs != null) tool,
    ];
    expect(tools, isNotEmpty);
    for (final tool in tools) {
      final SavedInputs(:fields, :onOpen, :shared) = tool.savedInputs!;
      final known = {for (final field in tool.body.fields) field.id: field};
      expect(fields, isNotEmpty, reason: tool.id);
      expect(known.keys, containsAll(fields), reason: tool.id);
      for (final MapEntry(:key, :value) in onOpen.entries) {
        final field = known[key]!;
        expect(
          validateValues([field], {key: value}, catalogs: catalogs),
          isA<Ok<FieldValues>>(),
          reason: '${tool.id}.$key',
        );
      }
      if (shared != null) expect(shared, matches(r'^[a-z_]+$'));
    }
  });
}
