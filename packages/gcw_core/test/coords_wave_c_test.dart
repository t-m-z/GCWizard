// Bezugssystem wechseln, Rückwärtseinschnitt, Variable Koordinate, Koordinate
// einmessen und die gemeinsame Formelrechnung (ADR-0016).
import 'dart:math';

import 'package:gcw_core/domain/coordinates/averaging.dart';
import 'package:gcw_core/domain/coordinates/datum_shift.dart';
import 'package:gcw_core/domain/coordinates/geodesy.dart';
import 'package:gcw_core/domain/coordinates/resection.dart';
import 'package:gcw_core/domain/formulas/formula.dart';
import 'package:gcw_core/domain/formulas/formula_mask.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _wgs84 = Ellipsoid.wgs84;

double _distance(Coordinate a, Coordinate b) =>
    distanceBearing(a, b, _wgs84).distance;

void main() {
  group('Formeln', () {
    const values = {
      // Aus den Tests der alten App.
      '36^(1:2)': '6',
      'phi × 2': '3.2360679775',
      'log(100,10)': '0.5',
      'log(10,100)': '2',
      '\u1D28 * \u03A0': '9.869604401089',
      '5! + 1': '121',
      'nth(round(11653180/56*0.006,0),2)': '2',
      'e(1)': '2.718281828459',
      'e^8': '2980.957987041728',
      'ln10': '2.302585092994',
      'log10e': '0.434294481903',
      'sqrt5': '2.2360679775',
      'arcsin(0.2) + sin(2)': '1.110655347616',
      'SINDEG(90)': '1',
      'round(round(4.555, 2), 3)': '4.56',
      'csi(99,88)': '7',
      'csi(99) + csi(88)': '16',
      'nth(1234.0,2,6)': '234',
      'nth(1234.1,2,6)': '234.1',
      'nth(1234.1,5,6)': '0.1',
      'nth(1234.1,5)': '0',
      'nth(1234.1,-1,5)': '1234',
      'nth(1234.1, 4, -1)': '4',
      'cs(sqrt(121))': '2',
      '(bww("vga")*bww("usb"))': '1260',
      "len('A B') + av(\"c2\")": '8',
      '"A""B"': 'AB',
      '"ABCD\'"': "ABCD'",
      '3²': '9',
      '-2^2': '-4',
      '2^-1': '0.5',
      '2^3^2': '512',
      '(-8)^(2/3)': '4',
      '3 – 5': '-2',
      '10^22': '10000000000000000000000',
      // In der alten App falsch.
      'e^2+1': '8.389056098931',
      'arcsindeg(0.5)': '30',
      'arctandeg(1)': '45',
      'arccosdeg(0)': '90',
    };
    for (final MapEntry(:key, :value) in values.entries) {
      test(key, () => expect(evaluateFormula(key), value));
    }

    test('große ganze Zahlen sind genau', () {
      const values = {
        '12345678901234567890+1': '12345678901234567891',
        '3^50': '717897987691852588770249',
        '25!': '15511210043330985984000000',
        '200!/198!': '39800',
        '7^1234%100': '49',
        'cs(2^100)': '115',
        'nth(2^100, 2, 4)': '267',
        'max(3^40, 3^41) - 3^41': '0',
        '(-3)^41': '-36472996377170786403',
        '2.5*2*10^20+1': '500000000000000000001',
        '10^25/5^25': '33554432',
        '0^99999999999999999999': '0',
        '(-1)^99999999999999999999': '-1',
        '0^0': '1',
        // Ab hier rechnet die Formel wieder mit Kommazahlen.
        '2^60/3': '384307168202282304',
      };
      for (final MapEntry(:key, :value) in values.entries) {
        expect(evaluateFormula(key), value, reason: key);
      }
      for (final text in ['10^5000', '9999999999!', '2^99999999999999999999']) {
        expect(evaluateFormula(text), isNull, reason: text);
      }
    });

    test('nicht berechenbar', () {
      for (final text in [
        '', ' ', '()', '[]', '?!', 'A', 'e', '8e', '3(20+100)', '1 2', '1,5', //
        '"', '\'ABCD"', '"A"1', 'len(abc)', 'cs(12', '1/0', '(-1)!', 'log(5)',
        'cs()', 'sin', '5 +',
      ]) {
        expect(evaluateFormula(text), isNull, reason: text);
      }
    });

    test('Syntaxbaum', () {
      expect(
        parseFormula('2*pi'),
        isA<FormulaOperation>()
            .having((n) => n.operator, 'operator', '*')
            .having((n) => n.parts, 'parts', hasLength(2)),
      );
    });

    test('Variablen: Klammern, Funktionen und Texte bleiben fest', () {
      String fill(String text, Map<String, int> values) =>
          FormulaMask(text, values.keys).fill(values);
      expect(
        fill('N 52 [QR].[S+T*U*2] E 12 [V*W].[XY + Z]', {
          'Q': 1, 'R': 0, 'S': 200, 'T': 20, 'U': 12, 'V': 9, 'W': 4, //
          'X': 30, 'Y': 4, 'Z': 50,
        }),
        'N 52 10.680 E 12 36.354',
      );
      expect(fill('[sin(I)+S]', {'I': 0, 'S': 2}), '2');
      expect(fill('[2*pi+P]', {'P': 1, 'I': 5}), '7.28318530718');
      expect(fill('[PIT]', {'P': 1, 'I': 2, 'T': 3}), '123');
      expect(fill("[len('AB')+A]", {'A': 5}), '7');
      expect(fill('[e(e)]', {'E': 2}), '7.389056098931');
      expect(fill('[A][AB]', {'A': 1, 'AB': 7}), '17');
      expect(fill('[A][B+]', {'A': 1, 'B': 2}), '1[2+]');
      expect(fill("N 52° 30.123' E 11° 20.E4'", {'E': 5}), contains("20.54'"));
    });
  });

  group('Rückwärtseinschnitt', () {
    test('Beispiele der alten App', () async {
      for (final (a, ab, b, bc, c, List<Coordinate> expected) in [
        (
          const Coordinate(49.6647, 10.7999), 28.5, //
          const Coordinate(49.6713, 10.8051), 22.5,
          const Coordinate(49.6739, 10.8132),
          const [
            Coordinate(49.678865, 10.792505),
            Coordinate(49.660435, 10.821665),
          ],
        ),
        (
          const Coordinate(53.963431, 16.264892), 141.0, //
          const Coordinate(49.838948, 16.539551), 126.4,
          const Coordinate(52.242173, 19.989258),
          const [Coordinate(51.808181, 17.591589)],
        ),
        (
          const Coordinate(0.844036, 174.949591), 52.5, //
          const Coordinate(38.641149, -12.850702), 150.1,
          const Coordinate(-11.277231, -178.876092),
          const [
            Coordinate(5.292156, -0.384757),
            Coordinate(-7.221408, -179.696681),
          ],
        ),
      ]) {
        final found = await resection(a, ab, b, bc, c, _wgs84);
        for (final point in expected) {
          expect(found.any((p) => _distance(p, point) < 2), isTrue);
        }
      }
    });

    test('zufällige Standorte werden wiedergefunden', () async {
      final random = Random(3);
      for (var i = 0; i < 60; i++) {
        final point = Coordinate(
          random.nextDouble() * 150 - 75,
          random.nextDouble() * 360 - 180,
        );
        final far = pow(10, 2 + random.nextDouble() * 4).toDouble();
        final targets = [
          for (var k = 0; k < 3; k++)
            projection(
              point,
              random.nextDouble() * 360,
              far * (0.2 + random.nextDouble()),
              _wgs84,
            ),
        ];
        final [a, b, c] = [
          for (final t in targets)
            distanceBearing(point, t, _wgs84).bearingAToB,
        ];
        // Nahe am Kreis durch die drei Punkte ist der Standort unbestimmt.
        final found = await resection(
          targets[0],
          (b - a) % 360,
          targets[1],
          (c - b) % 360,
          targets[2],
          _wgs84,
        );
        expect(
          found.any((p) => _distance(p, point) < 1),
          isTrue,
          reason: '$i $point $targets',
        );
      }
    });

    test('Fehler', () async {
      final values = {
        'a': '50, 10', 'format': 'coords_dec', 'angle_ab': 20, //
        'b': '50, 10', 'b.format': 'coords_dec', 'angle_bc': 20,
        'c': '51, 10', 'c.format': 'coords_dec',
      };
      final error = await runErr('coords_resection', values);
      expect(error.code, 'error_coords_resection_equal');
      expect(error.fields['field'], 'b');
    });
  });

  group('Bezugssystem', () {
    Future<List<({String labelKey, ToolOutput output})>> run(
      String text,
      String from,
      String to, {
      String format = 'coords_dec',
    }) async => (await runOk('coords_ellipsoidtransform', {
      'coordinate': text,
      'format': format,
      'from': from,
      'to': to,
    }) as SectionsOutput).sections;

    test('Format mit eigenem Bezugssystem nur von WGS84 aus', () async {
      final error = await runErr('coords_ellipsoidtransform', {
        'coordinate': '2600000 1200000',
        'format': 'coords_swissgrid',
        'from': 'dhdn_2001',
        'to': 'wgs84',
      });
      expect(error.code, 'error_coords_ellipsoidtransform_format');
    });

    test('nach WGS84 und zurück', () async {
      final there = await run('52.5, 13.4', 'wgs84', 'dhdn_2001');
      expect(there.map((s) => s.labelKey), contains('coord.utm'));
      expect(
        there.map((s) => s.labelKey),
        isNot(contains('coord.gausskrueger')),
      );
      // Eigenes Bezugssystem oder Code für WGS84: hier wären sie falsch.
      expect(
        there.map((s) => s.labelKey),
        isNot(anyElement(anyOf('coord.swissgrid', 'coord.geohash'))),
      );
      final text =
          (there.firstWhere((s) => s.labelKey == 'coord.dec').output
                  as TextOutput)
              .value;
      final back = await run(text.replaceAll('\n', ' '), 'dhdn_2001', 'wgs84');
      final point = (back.first.output as CoordinateOutput).coordinate;
      expect(_distance(point, const Coordinate(52.5, 13.4)), lessThan(0.05));
    });

    test('Werte von 1995 und 2001 liegen nah beieinander', () {
      // Mit den falschen Vorzeichen der alten App waren es bei S42/83 13 m.
      for (final (a, b, at, limit) in const [
        ('s42_1995', 's42_2001', Coordinate(52.5, 13.4), 3.0),
        ('dhdn_1995', 'dhdn_2001', Coordinate(50, 8), 5.0),
      ]) {
        expect(
          _distance(
            shiftDatum(at, datums[a]!, back: false),
            shiftDatum(at, datums[b]!, back: false),
          ),
          lessThan(limit),
          reason: a,
        );
      }
    });

    test('ED50: nahe an der Verschiebung von EPSG:1133', () {
      // -87, -98, -121 ohne Drehung; die alte App lag 15 m daneben.
      final shifted = shiftDatum(
        const Coordinate(52.5, 8),
        datums['ed50']!,
        back: false,
      );
      expect(
        _distance(shifted, const Coordinate(52.49925572, 7.99874929)),
        lessThan(1),
      );
    });

    test('Irland: gegen die EPSG-Formel (Position Vector) gerechnet', () {
      final shifted = shiftDatum(
        const Coordinate(53.35, -6.26),
        datums['irl_1965']!,
        back: false,
      );
      expect(
        _distance(shifted, const Coordinate(53.35023709, -6.26095925)),
        lessThan(0.1),
      );
    });

    test('Gauß-Krüger ist immer schon WGS84', () async {
      final error = await runErr('coords_ellipsoidtransform', {
        'coordinate': '3550000 5800000',
        'format': 'coords_gausskrueger',
        'subtype': 'coords_gausskrueger_gk3',
        'from': 'dhdn_2001',
        'to': 'wgs84',
      });
      expect(error.code, 'error_coords_ellipsoidtransform_format');
    });
  });

  group('Variable Koordinate', () {
    Future<CoordinateListOutput> run(Map<String, Object?> values) async {
      final output = await runOk('coords_variablecoordinate', values);
      final first = (output as SectionsOutput).sections.first.output;
      return first is CoordinateOutput
          ? CoordinateListOutput([first.coordinate])
          : first as CoordinateListOutput;
    }

    test('Formeln und Projektion wie in der alten App', () async {
      final output = await run({
        'coordinate': 'N 51.[A][A+1] E [B][B^A].[4]23',
        'variables': 'A = 1-3\nB = 4-0#2,1\nC = 12,34',
        'bearing': 'A00.B',
        'distance': '[A*2]50, [B+5]',
      });
      // Die alte App nahm auch 416° und 464° Ost als Koordinate: zwölf.
      expect(output.coordinates, hasLength(10));
      expect(
        _distance(
          output.coordinates.first,
          const Coordinate(51.11960894786239, 0.42652334719892887),
        ),
        lessThan(0.001),
      );
      expect(output.details!.values.first, 'A = 1, B = 0, C = 12');
    });

    test('Kommastellen links auffüllen, E als Variable', () async {
      const values = {
        'coordinate': 'N 52° 30.123 E 11° [20.E4]',
        'variables': 'E=5',
      };
      Future<double> longitude(String padding) async =>
          (await run({...values, 'padding': padding}))
              .coordinates
              .single
              .longitude;
      expect(await longitude('right'), closeTo(11.342333, 1e-6));
      expect(await longitude('left'), closeTo(11.334233, 1e-6));
    });

    test('ohne Variablen, nur mit Entfernung, rückwärts', () async {
      final start = await run({'coordinate': 'N 50 54.216 E 011 35.215'});
      final north = await run({
        'coordinate': 'N 50 54.216 E 011 35.215',
        'distance': '2*500',
      });
      final south = await run({
        'coordinate': 'N 50 54.216 E 011 35.215',
        'distance': '1',
        'unit': 'kilometer',
        'reverse': true,
      });
      final point = start.coordinates.single;
      expect(north.coordinates.single.latitude, greaterThan(point.latitude));
      expect(south.coordinates.single.latitude, lessThan(point.latitude));
      expect(
        _distance(north.coordinates.single, south.coordinates.single),
        closeTo(2000, 0.01),
      );
    });

    test('Fehler', () async {
      final none = await runErr('coords_variablecoordinate', {
        'coordinate': 'N 52 A E 13 B',
        'variables': 'E=1',
      });
      expect(none.code, 'error_coords_variablecoordinate_none');
      expect(none.fields['text'], 'N 52 A 1 13 B');
      final many = await runErr('coords_variablecoordinate', {
        'coordinate': 'N 52 A E 13 B',
        'variables': 'A=0-99\nB=0-99',
      });
      expect(many.code, 'error_coords_variablecoordinate_many');
    });
  });

  group('Einmessen', () {
    test('genaue Messungen zählen mehr', () async {
      final output = await runOk('coords_averaging', {
        'measurements': '52.0, 13.0; 5\n\nN 52° 00.006 E 013° 00.000; 15',
      }) as SectionsOutput;
      final point =
          (output.sections.first.output as CoordinateOutput).coordinate;
      expect(point.latitude, closeTo(52.000025, 1e-9));
      final scene = (output.sections.last.output as MapOutput).scene;
      expect(scene.points, hasLength(3));
    });

    test('über die Datumsgrenze', () {
      final (:point, accuracy: _) = averageMeasurements([
        (point: const Coordinate(0, 179.9999), accuracy: 5),
        (point: const Coordinate(0, -179.9999), accuracy: 5),
      ], _wgs84);
      expect(point.longitude.abs(), closeTo(180, 1e-9));
    });

    test('Fehler nennt die Zeile', () async {
      final error = await runErr('coords_averaging', {
        'measurements': '52.0, 13.0; 5\n52.0, 13.0',
      });
      expect(error.code, 'error_coords_averaging_line');
      expect(error.fields['line'], '52.0, 13.0');
    });
  });
}
