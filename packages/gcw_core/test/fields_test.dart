// Zentrale Feldprüfung (ADR-0042, TOOL-039/041) und die Erweiterungspunkte
// Einheiten, Konstanten, Alphabete (EXT-038–040) sowie Gruppen (T3).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Ein Fall: Feldart, Rohwert, erwarteter Fehlercode (`null` = gültig).
typedef FieldCase = ({String name, FieldKind kind, Object? raw, String? code});

void main() {
  group('validateValues je Feldart', () {
    const choices = [Choice('a', 'x'), Choice('b', 'y')];
    final cases = <FieldCase>[
      (name: 'Text ok', kind: const TextFieldKind(), raw: 'x', code: null),
      (
        name: 'Text falsch',
        kind: const TextFieldKind(),
        raw: 3,
        code: 'error_field_type',
      ),
      (name: 'Integer ok', kind: const IntegerFieldKind(), raw: 3, code: null),
      (
        name: 'Integer 1.5',
        kind: const IntegerFieldKind(),
        raw: 1.5,
        code: 'error_field_integer',
      ),
      (
        name: 'Integer < min',
        kind: const IntegerFieldKind(min: 0),
        raw: -1,
        code: 'error_field_range',
      ),
      (
        name: 'Integer > max',
        kind: const IntegerFieldKind(max: 9),
        raw: 10,
        code: 'error_field_range',
      ),
      (
        name: 'Decimal aus int',
        kind: const DecimalFieldKind(),
        raw: 2,
        code: null,
      ),
      (
        name: 'Decimal Text',
        kind: const DecimalFieldKind(),
        raw: '2',
        code: 'error_field_type',
      ),
      (name: 'Flag ok', kind: const FlagFieldKind(), raw: true, code: null),
      (
        name: 'Flag Zahl',
        kind: const FlagFieldKind(),
        raw: 1,
        code: 'error_field_type',
      ),
      (
        name: 'Choice ok',
        kind: const ChoiceFieldKind(choices),
        raw: 'a',
        code: null,
      ),
      (
        name: 'Choice fremd',
        kind: const ChoiceFieldKind(choices),
        raw: 'z',
        code: 'error_choice_unknown',
      ),
      (
        name: 'Multi ok',
        kind: const MultiFieldKind(choices),
        raw: ['a', 'b'],
        code: null,
      ),
      (
        name: 'Multi fremd',
        kind: const MultiFieldKind(choices),
        raw: ['z'],
        code: 'error_choice_unknown',
      ),
      (
        name: 'Multi kein List',
        kind: const MultiFieldKind(choices),
        raw: 'a',
        code: 'error_field_type',
      ),
      (
        name: 'Unit ok',
        kind: const UnitFieldKind(category: 'length'),
        raw: 'mile',
        code: null,
      ),
      (
        name: 'Unit fremde Kategorie',
        kind: const UnitFieldKind(category: 'length'),
        raw: 'kelvin',
        code: 'error_choice_unknown',
      ),
      (
        name: 'Alphabet ok',
        kind: const AlphabetFieldKind(),
        raw: 'de',
        code: null,
      ),
      (
        name: 'Alphabet fremd',
        kind: const AlphabetFieldKind(),
        raw: 'xx',
        code: 'error_choice_unknown',
      ),
    ];
    for (final c in cases) {
      test(c.name, () {
        final result = validateValues(
          [FieldSpec('f', 'f', c.kind)],
          {'f': c.raw},
          catalogs: catalogs, // die echten Kataloge (ARC-030)
        );
        switch (result) {
          case Ok():
            expect(c.code, isNull);
          case Err(:final error):
            expect(error.code, c.code);
            expect(error.fields['field'], 'f');
        }
      });
    }

    // ARC-030: Der Kern prüft gegen hereingereichte Kataloge, nicht gegen
    // die generierten Listen. Ein Test kann deshalb einen eigenen übergeben.
    test('eigener Katalog: nur dessen Alphabete gelten', () {
      const own = Catalogs(
        alphabets: [
          AlphabetInfo('test', 'test', {'A': 1}),
        ],
      );
      final field = [const FieldSpec('f', 'f', AlphabetFieldKind())];
      expect(
        validateValues(field, {'f': 'test'}, catalogs: own),
        isA<Ok<FieldValues>>(),
      );
      final other = validateValues(field, {
        'f': alphabets.first.key,
      }, catalogs: own);
      expect((other as Err).error.code, 'error_choice_unknown');
    });

    test('fehlender Wert ohne Startwert -> error_field_missing', () {
      final result = validateValues([
        const FieldSpec('f', 'f', TextFieldKind()),
      ], {});
      expect((result as Err).error.code, 'error_field_missing');
    });

    test('fehlender Wert mit Startwert -> Startwert', () {
      final result = validateValues([
        const FieldSpec('f', 'f', IntegerFieldKind(), defaultValue: 7),
      ], {});
      expect((result as Ok<FieldValues>).value.integer('f'), 7);
    });

    test('Untertyp muss zum Format passen (TOOL-039)', () async {
      final wrong = await runErr('coordinate_format', {
        'input': '1 2',
        'format': 'coords_gausskrueger',
        'subtype': 'gk9',
      });
      expect(wrong.code, 'error_choice_unknown');
      final foreign = await runErr('coordinate_format', {
        'input': '1, 2',
        'format': 'coords_dec',
        'subtype': 'gk1',
      });
      expect(foreign.fields['field'], 'subtype');
    });

    test('Feld-IDs: kein _ am Anfang, keine reservierten Namen (TOOL-004)', () {
      const reserved = {memberKey, modeKey, formatKey, subtypeKey};
      for (final tool in toolDefinitions) {
        for (final field in tool.body.fields) {
          expect(field.id.startsWith('_'), isFalse, reason: tool.id);
          expect(reserved.contains(field.id), isFalse, reason: tool.id);
        }
      }
    });

    test('unbekannter Schlüssel -> error_field_unknown', () {
      final result = validateValues([], {'x': 1});
      expect((result as Err).error.code, 'error_field_unknown');
    });
  });

  group('Einheiten (EXT-038)', () {
    test('1 km = 0.621371 mi', () async {
      final output = await runOk('unit_converter', {
        'category': 'length',
        'value': 1,
        'from': 'kilometer',
        'to': 'mile',
      });
      expect((output as NumberOutput).value, closeTo(0.621371, 1e-6));
    });

    test('100 °C = 212 °F (factor + offset)', () async {
      final output = await runOk('unit_converter', {
        'category': 'temperature',
        'value': 100,
        'from': 'celsius',
        'to': 'fahrenheit',
      });
      expect((output as NumberOutput).value, closeTo(212, 1e-9));
    });

    test('Einheit passt nicht zur Kategorie -> error_choice_unknown', () async {
      final error = await runErr('unit_converter', {
        'category': 'temperature',
        'from': 'kilometer',
        'to': 'kelvin',
      });
      expect(error.code, 'error_choice_unknown');
      expect(error.fields['field'], 'from');
    });
  });

  group('Konstanten und Alphabete (EXT-039/040)', () {
    test('Lichtgeschwindigkeit', () async {
      final output = await runOk('constants', {'constant': 'speed_of_light'});
      expect((output as TextOutput).value, 'c = 299792458 m/s');
    });

    test('HALLO mit A–Z = 48', () async {
      final output = await runOk('alphabet_values', {'input': 'HALLO'});
      expect((output as TextOutput).value, '8 1 12 12 15 = 48');
    });

    test('Ä zählt nur im deutschen Alphabet', () async {
      final az = await runOk('alphabet_values', {'input': 'Ä'});
      final de = await runOk('alphabet_values', {
        'input': 'ä',
        'alphabet': 'de',
      });
      expect((az as TextOutput).value, contains('(+1 ?)'));
      expect((de as TextOutput).value, '27 = 27');
    });
  });

  group('Gruppen und Reihenfolge (T3)', () {
    test('order, dann id – unabhängig von der Eingangsreihenfolge', () {
      final groups = toolGroups(toolDefinitions.reversed.toList());
      expect(groups['group.letter_codes']!.map((d) => d.id), [
        'rotation_rot13',
        'alphabet_values',
        'base64',
        'beghilos',
        'multi_tool',
      ]);
    });
  });
}
