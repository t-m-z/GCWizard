import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Ein Fall ist ein Record, kein `Map<String, Object?>` (TEST-026).
/// Jeder Fall wird ein eigener Test (TEST-027), der Name nennt Ergebnis (TEST-028).
typedef SequenceCase = ({String member, String query, int arg, num expected});
typedef CoordCase = ({String format, String input, double? lat});

void main() {
  group('Zahlenfolgen-Familie', () {
    final cases = <SequenceCase>[
      (member: 'natural_numbers', query: 'nth', arg: 0, expected: 1),
      (member: 'natural_numbers', query: 'nth', arg: 9, expected: 10),
      (member: 'fibonacci', query: 'nth', arg: 10, expected: 55),
      (member: 'primes', query: 'nth', arg: 4, expected: 11),
      // „Vorkommen suchen“ kommt für jede Folge aus `findInSequence` (T4).
      (member: 'fibonacci', query: 'find', arg: 55, expected: 10),
      (member: 'primes', query: 'find', arg: 11, expected: 4),
    ];
    for (final c in cases) {
      test('${c.member} ${c.query}(${c.arg}) -> ${c.expected}', () async {
        final output = await runOk('number_sequences', {
          'member': c.member,
          'query': c.query,
          if (c.query == 'nth') 'index': c.arg else 'value': c.arg,
        });
        expect((output as NumberOutput).value, c.expected);
      });
    }

    test('Wert nicht in der Folge -> error_value_not_in_sequence', () async {
      final error = await runErr('number_sequences', {
        'member': 'primes',
        'query': 'find',
        'value': 12,
      });
      expect(error.code, 'error_value_not_in_sequence');
    });

    test('unbekanntes Mitglied -> error_member_unknown', () async {
      final error = await runErr('number_sequences', {'member': 'nope'});
      expect(error.code, 'error_member_unknown');
    });

    test('negativer Index -> error_field_range (aus min: 0)', () async {
      final error = await runErr('number_sequences', {
        'member': 'fibonacci',
        'index': -1,
      });
      expect(error.code, 'error_field_range');
    });
  });

  group('Koordinatenformate', () {
    final cases = <CoordCase>[
      (format: 'coords_dec', input: '50.02057, 8.20575', lat: 50.02057),
      (format: 'coords_dmm', input: 'N 50 01.234 E 008 12.345', lat: 50.020567),
      (
        format: 'coords_dms',
        input: 'N 50 01 14.04 E 008 12 20.7',
        lat: 50.020567,
      ),
      (format: 'coords_dmm', input: 'hier nichts', lat: null),
    ];
    for (final c in cases) {
      test('${c.format}: ${c.input}', () {
        final format = coordinateFormatByKey(c.format)!;
        final parsed = format.parse(c.input);
        if (c.lat == null) {
          expect(parsed, isNull);
        } else {
          expect(parsed, isNotNull);
          expect(parsed!.$1, closeTo(c.lat!, 0.000001));
        }
      });
    }

    test('Präfix-Modus ignoriert Zusatztext', () {
      final format = coordinateFormatByKey('coords_dmm')!;
      final parsed = parseCoordinate(format, 'N 50 01.234 E 008 12.345 Zusatz');
      expect(parsed, isNotNull);
      expect(parsed!.$1, closeTo(50.020567, 0.000001));
    });

    test('Untertypen sind Daten', () {
      expect(coordinateFormatByKey('coords_gk')!.subtypes, contains('gk5'));
    });

    test('ohne format gilt sichtbar das erste Format', () async {
      final output = await runOk('coordinate_format', {'input': '50.5, 8.25'});
      expect((output as TextOutput).value, '50.500000, 8.250000');
    });

    test('unbekanntes Format -> error_coordinate_format', () async {
      final error = await runErr('coordinate_format', {
        'input': '1, 2',
        'format': 'nope',
      });
      expect(error.code, 'error_coordinate_format');
    });
  });
}
