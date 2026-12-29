import 'dart:math';

import 'package:gcw_core/domain/coordinates/datum_shift.dart';
import 'package:gcw_core/domain/coordinates/formats/gauss_krueger.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'coordinate_format_cases.dart';

/// Diese Formate gelten nur in einem Teil Europas. Bei Gauß-Krüger gibt es wie
/// in der alten App die Meridianstreifen 6°, 9°, 12° und 15°.
const _regional = <String, _Region>{
  'coords_gausskrueger': (south: 46, north: 56, west: 4.6, east: 16.4),
  'coords_lambert': (south: 46, north: 56, west: 4.6, east: 16.4),
  'coords_swissgrid': (south: 45.7, north: 47.9, west: 5.8, east: 10.6),
  'coords_swissgridplus': (south: 45.7, north: 47.9, west: 5.8, east: 10.6),
  'coords_dutchgrid': (south: 50.7, north: 53.6, west: 3.3, east: 7.3),
  'coords_dfcigrid': (south: 43, north: 50, west: -1, east: 7),
};

typedef _Region = ({double south, double north, double west, double east});

/// Wie genau ein Format ist, in Grad; ohne Eintrag ein Millionstel.
const _tolerance = {
  'coords_dfcigrid': 0.03,
  'coords_gars': 0.0834,
  'coords_makaney': 1.1e-4,
  // Höchstens 7,3 m, bei 80° Breite sind das so viele Grad in der Länge.
  'coords_mapcode': 4e-4,
  'coords_reversewhereigo_waldmeister': 1e-5,
  'coords_reversewherigo_10y_waldmeister': 1e-5,
  'coords_reversewhereigo_day1976': 4e-4,
  'coords_reversewherigo_hebi63': 1.7e-5,
};

/// Formate gegen die Beispiele der alten App (COMP-005).
void main() {
  CoordinateFormatInfo format(String key) => coordinateFormatByKey(key)!;

  void expectCoordinate(Coordinate? actual, (double, double)? expected) {
    if (expected == null) return expect(actual, isNull);
    expect(actual, isNotNull);
    expect(actual!.latitude, closeTo(expected.$1, 1e-8));
    // 180 und -180 sind derselbe Meridian.
    final turn = (actual.longitude - expected.$2).abs();
    expect(min(turn, 360 - turn), lessThan(1e-8));
  }

  for (final (key, cases) in [
    ('coords_dec', decCases),
    ('coords_dmm', dmmCases),
    ('coords_dms', dmsCases),
  ]) {
    group('$key: eingefügter Text', () {
      for (final (text, expected) in cases) {
        test(text, () {
          final f = format(key);
          expectCoordinate(f.parse(text, f.options(), whole: false), expected);
        });
      }
    });
  }

  group('coords_utm', () {
    for (final (text, expected) in utmCases) {
      test(text, () {
        final sphere = CoordinateOptions(
          ellipsoid: ellipsoidByName('coords_ellipsoid_earthsphere')!,
        );
        final f = format('coords_utm');
        expectCoordinate(f.parse(text, sphere, whole: true), expected);
      });
    }
  });

  group('coords_gausskrueger', () {
    // Die alten Beispiele rechnen ohne Bezugssystem (GK 1 auf einer Kugel);
    // hier zählt, welcher Text gelesen wird.
    for (final (text, expected) in gausskruegerCases) {
      test(text, () {
        final f = format('coords_gausskrueger');
        final actual = f.parse(text, f.options(), whole: true);
        expect(actual == null, expected == null);
        if (expected != null) {
          expect(actual!.latitude, closeTo(expected.$1, 0.01));
          expect(actual.longitude, closeTo(expected.$2, 0.01));
        }
      });
    }
  });

  group('Hin und zurück', () {
    for (final f in coordinateFormats) {
      final subtypes = f.subtypes.isEmpty
          ? <String?>[null]
          : [for (final s in f.subtypes) s.key];
      for (final subtype in subtypes) {
        test('${f.key} ${subtype ?? ''}', () {
          final random = Random(1);
          final options = f.options(subtype);
          final region =
              _regional[f.key] ??
              const (south: -80, north: 80, west: -180, east: 180);
          final tolerance = subtype == 'coords_lambert_72'
              ? 1e-5
              : _tolerance[f.key] ?? 1e-6;
          for (var i = 0; i < 2000; i++) {
            final point = Coordinate(
              region.south +
                  random.nextDouble() * (region.north - region.south),
              region.west + random.nextDouble() * (region.east - region.west),
            );
            final text = f.format(point, options);
            final read = parseCoordinate(f, text, options);
            expect(read, isNotNull, reason: text);
            expect(
              read!.latitude,
              closeTo(point.latitude, tolerance),
              reason: text,
            );
            expect(
              read.longitude,
              closeTo(point.longitude, tolerance),
              reason: text,
            );
            // Teilfelder ergeben zusammen wieder dieselbe Koordinate.
            if (f.parts.isEmpty) continue;
            final parts = f.partValues(point, options);
            expect(parts, hasLength(f.parts.length), reason: text);
            expect(
              parseCoordinate(f, parts.join(' '), options),
              read,
              reason: text,
            );
          }
        });
      }
    }
  });

  group('Ausgabe wie in der alten App', () {
    const point = Coordinate(52.2052, -20.2052);
    String write(String key, [Coordinate c = point]) {
      final f = format(key);
      return f.format(c, f.options());
    }

    test('Dezimalgrad', () {
      expect(write('coords_dec'), '52.2052\n-020.2052');
      expect(write('coords_dec', const Coordinate(1, 2)), '01.000\n002.000');
      expect(
        write('coords_dec', const Coordinate(-0.00000000001, 0)),
        '00.000\n000.000',
      );
    });
    test('Grad und Minuten', () {
      expect(write('coords_dmm'), "N 52° 12.312'\nW 020° 12.312'");
    });
    test('Grad, Minuten, Sekunden', () {
      expect(write('coords_dms'), 'N 52° 12\' 18.72"\nW 020° 12\' 18.72"');
    });
    test('Rundung auf 60 zählt weiter', () {
      const almost = Coordinate(51.99999999999999, 8.99999999999999);
      expect(write('coords_dmm', almost), "N 52° 00.000'\nE 009° 00.000'");
      expect(
        write('coords_dms', almost),
        'N 52° 00\' 00.00"\nE 009° 00\' 00.00"',
      );
    });
    test('UTM', () {
      expect(
        write('coords_utm', const Coordinate(50, 9)),
        '32 U 500000.0 5538630.7033',
      );
    });
  });

  group('Eingabe', () {
    test('Teilfelder außerhalb des Bereichs sind ein Fehler', () {
      for (final text in ['N 50 75.5 E 8 10', 'N 91 0 E 8 10']) {
        expect(parseCoordinate(format('coords_dmm'), text), isNull);
      }
      expect(parseCoordinate(format('coords_utm'), '61 U 500000 1'), isNull);
    });

    test('Zusatztext nach der Koordinate stört nicht', () {
      expectCoordinate(
        parseCoordinate(
          format('coords_dmm'),
          'N 50 01.234 E 008 12.345 Zusatz',
        ),
        (50.02056666666667, 8.20575),
      );
    });
  });

  group('Erkennung beim Einfügen (COMP-004)', () {
    List<String> keys(String text) => [
      for (final hit in recognizeCoordinates(coordinateFormats, text))
        hit.format.key,
    ];
    test('jede Schreibweise führt zu ihrem Format', () {
      expect(keys('N 52° 12.312\' E 020° 12.312\''), ['coords_dmm']);
      expect(keys('N 52° 12\' 18.72" E 020° 12\' 18.72"'), ['coords_dms']);
      expect(keys('52.2052, 20.2052').first, 'coords_dec');
      expect(keys('32 U 500000 5538630'), ['coords_utm']);
      expect(keys('R: 3500000\nH: 5538630'), ['coords_gausskrueger']);
      expect(keys('kein Ort'), isEmpty);
    });
  });

  test('Bezugssystem: hin und zurück, auch jenseits von 90° Ost', () {
    for (final shift in gaussKruegerShifts) {
      for (final lon in [8.0, 120.0, -150.0]) {
        final point = Coordinate(50, lon);
        final back = shiftDatum(
          shiftDatum(point, shift, back: true),
          shift,
          back: false,
        );
        expect(back.latitude, closeTo(50, 1e-4));
        expect(back.longitude, closeTo(lon, 1e-4));
      }
    }
    expect(gaussKruegerSubtypes, hasLength(gaussKruegerShifts.length));
  });
}
