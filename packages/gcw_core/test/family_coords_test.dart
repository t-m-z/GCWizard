import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Ein Fall ist ein Record, kein `Map<String, Object?>` (TEST-026).
/// Jeder Fall wird ein eigener Test (TEST-027), der Name nennt Ergebnis (TEST-028).
typedef CoordCase = ({String format, String input, double? lat});

void main() {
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
