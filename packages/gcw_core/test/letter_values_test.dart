// Buchstabenwerte mit eigenem Alphabet und die Angabe `savedInputs`.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<String> _values(String input, String alphabet) async => ((await runOk(
  'alphabet_values',
  {'input': input, 'alphabet': 'custom', 'custom_alphabet': alphabet},
)) as TextOutput).value;

Future<String> _error(String alphabet) async => (await runErr(
  'alphabet_values',
  {'input': 'A', 'alphabet': 'custom', 'custom_alphabet': alphabet},
)).code;

void main() {
  test('Buchstaben ohne Werte zählen ab 1', () async {
    expect(await _values('cab', 'XAB C'), '4 2 3 = 9');
  });

  test('Zeichenfolgen, mehrere Werte, ß', () async {
    const alphabet = 'S = 1\nC=2\nH: 3\nsch = 40\n\nÄ = 1, 5\nß = 7+7\n== 9';
    // Die längste Folge zählt, ein Rest wird einzeln gelesen.
    expect(await _values('Schsc', alphabet), '40 1 2 = 43');
    expect(await _values('äß =', alphabet), '1 5 7 7 9 = 29');
    expect(await _values('S?😀 S', alphabet), '1 1 = 2  (+2 ?)');
  });

  test('Fehler im eigenen Alphabet', () async {
    expect(await _error(' \n'), 'error_field_missing');
    expect(await _error('A = 1\nB = x'), 'error_letter_syntax');
    expect(await _error('A = 1\nB'), 'error_letter_syntax');
    expect(await _error('A = 1\na = 2'), 'error_letter_twice');
    expect(await _error('ABA'), 'error_letter_twice');
  });

  test('Ohne „custom“ bleibt das Feld unbeachtet', () async {
    final output = await runOk('alphabet_values', {
      'input': 'A',
      'custom_alphabet': '???',
    });
    expect((output as TextOutput).value, '1 = 1');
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
