import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Koordinatenfelder und die Tools, die damit rechnen. Die Formate selbst
/// prüft `domain/coordinate_formats_test.dart`.
void main() {
  group('Koordinatenformat', () {
    test('ohne format gilt Grad und Dezimalminuten', () async {
      final output = await runOk('coordinate_format', {
        'input': 'N 50 30.0 E 008 15.0',
      });
      expect(output.copy, '50.500, 8.250');
    });

    test('Untertyp ohne Angabe ist der erste', () async {
      final values = {
        'input': '3500000 5540000',
        'format': 'coords_gausskrueger',
      };
      final first = await runOk('coordinate_format', values);
      final gk1 = await runOk('coordinate_format', {
        ...values,
        'subtype': 'coords_gausskrueger_gk1',
      });
      final gk5 = await runOk('coordinate_format', {
        ...values,
        'subtype': 'coords_gausskrueger_gk5',
      });
      expect(first.copy, gk1.copy);
      expect(gk5.copy, isNot(gk1.copy));
    });

    test('unbekanntes Format -> error_coordinate_format', () async {
      final error = await runErr('coordinate_format', {
        'input': '1, 2',
        'format': 'nope',
      });
      expect(error.code, 'error_coordinate_format');
    });

    test('nicht lesbar -> Fehler am Feld', () async {
      final error = await runErr('coordinate_format', {'input': 'nichts'});
      expect(error.code, 'error_coordinate_invalid');
      expect(error.fields['field'], 'input');
    });

    test('alle Formate: jedes einmal, mit üblichem Untertyp', () async {
      final output = await runOk('coordinate_format', {
        'input': '52.5162, 13.3777',
        'format': 'coords_dec',
        'all': true,
      }) as SectionsOutput;
      expect(output.sections, hasLength(3));
      expect(output.sections.first.output, isA<CoordinateOutput>());
      final rows = (output.sections[1].output as TableOutput).rows;
      expect(
        rows.map((row) => row.first),
        coordinateFormats.map((format) => format.titleKey),
      );
      expect(rows.every((row) => row.last.isNotEmpty), isTrue);
      expect(output.sections.last.output, isA<MapOutput>());
    });

    test('an den Polen und der Datumsgrenze bricht kein Format ab', () async {
      for (final text in ['90, 0', '-90, 180', '0, -180', '84, 179.9999999']) {
        final output = await runOk('coordinate_format', {
          'input': text,
          'format': 'coords_dec',
          'all': true,
        });
        expect(output, isA<SectionsOutput>(), reason: text);
      }
    });
  });

  group('Distanz und Peilung', () {
    const berlin = '52.5162, 13.3777';
    const munich = '48.1374, 11.5755';

    test('Werte wie in der alten App, dazu eine Karte', () async {
      final output = await runOk('distance_bearing', {
        'member': 'geodetic',
        'a': berlin,
        'format': 'coords_dec',
        'b': munich,
        'b.format': 'coords_dec',
      }) as SectionsOutput;
      final [distance, ab, ba, map] = [
        for (final s in output.sections) s.output,
      ];
      expect(double.parse(distance.copy!), closeTo(504000, 2000));
      expect(distance.display, matches(RegExp(r'^\d+\.\d{1,4} m$')));
      expect(double.parse(ab.copy!), closeTo(195, 2));
      expect(double.parse(ba.copy!), closeTo(14, 2));
      expect(ab.display, endsWith('°'));

      final scene = (map as MapOutput).scene;
      expect(map.copy, isNull);
      expect(scene.points.map((p) => p.labelKey), [
        'distance_bearing.a',
        'distance_bearing.b',
      ]);
      final path = scene.lines.single.path;
      expect(path.first, scene.points.first.coordinate);
      expect(path.last, scene.points.last.coordinate);
      expect(path.length, inInclusiveRange(900, 1100)); // alle 500 m
    });

    test('Einheit gilt für die Distanz', () async {
      Future<double> distance(String unit) async {
        final output = await runOk('distance_bearing', {
          'member': 'geodetic',
          'a': 'N 50 0 E 8 0',
          'b': 'N 51 0 E 8 0',
          'unit': unit,
        }) as SectionsOutput;
        return double.parse(output.sections.first.output.copy!);
      }

      expect(
        await distance('kilometer') * 1000,
        closeTo(await distance('meter'), 1e-3),
      );
    });

    test('jedes Feld hat sein eigenes Format', () async {
      final same = await runOk('distance_bearing', {
        'member': 'geodetic',
        'a': 'N 50 0 E 9 0',
        'b': '32 U 500000.0 5538630.7033',
        'b.format': 'coords_utm',
      }) as SectionsOutput;
      expect(double.parse(same.sections.first.output.copy!), closeTo(0, 0.001));
    });

    test('der Fehler steht am betroffenen Feld', () async {
      final error = await runErr('distance_bearing', {
        'member': 'geodetic',
        'a': 'N 50 0 E 9 0',
        'b': 'quatsch',
      });
      expect(error.fields['field'], 'b');
    });

    test('lange Linien bleiben überschaubar', () async {
      final output = await runOk('distance_bearing', {
        'member': 'geodetic',
        'a': 'N 0 0 E 0 0',
        'b': 'N 10 0 E 170 0',
      }) as SectionsOutput;
      final map = output.sections.last.output as MapOutput;
      expect(map.scene.lines.single.path.length, lessThanOrEqualTo(2002));
    });
  });

  group('Wegpunktprojektion', () {
    const input = {
      'member': 'geodetic',
      'start': 'N 50 0 E 9 0',
      'distance': 12.5,
      'unit': 'kilometer',
      'bearing': 77.7,
    };
    CoordinateOutput end(ToolOutput output) =>
        (output as SectionsOutput).sections.first.output as CoordinateOutput;

    test('vorwärts und rückwärts heben sich auf', () async {
      final target = end(await runOk('waypoint_projection', input));
      final back = end(
        await runOk('waypoint_projection', {
          ...input,
          'start': target.copy,
          'format': 'coords_dec',
          'reverse': true,
        }),
      );
      expect(back.coordinate.latitude, closeTo(50, 1e-8));
      expect(back.coordinate.longitude, closeTo(9, 1e-8));
    });

    test('negative Entfernung ist ein Fehler', () async {
      final error = await runErr('waypoint_projection', {
        ...input,
        'distance': -1,
      });
      expect(error.fields['field'], 'distance');
    });

    test('Entfernung 0 liefert den Start', () async {
      final target = end(
        await runOk('waypoint_projection', {...input, 'distance': 0}),
      );
      expect(target.copy, '50.000, 9.000');
    });
  });

  group('Loxodrome', () {
    test('Kurs nach Osten bleibt auf dem Breitengrad', () async {
      final output = await runOk('waypoint_projection', {
        'member': 'rhumbline',
        'start': 'N 50 0 E 9 0',
        'distance': 1000,
        'unit': 'kilometer',
        'bearing': 90,
      }) as SectionsOutput;
      final end = (output.sections.first.output as CoordinateOutput).coordinate;
      expect(end.latitude, closeTo(50, 1e-9));
      final back = await runOk('waypoint_projection', {
        'member': 'rhumbline',
        'start': '${end.latitude}, ${end.longitude}',
        'format': 'coords_dec',
        'distance': 1000,
        'unit': 'kilometer',
        'bearing': 90,
        'reverse': true,
      }) as SectionsOutput;
      final start = (back.sections.first.output as CoordinateOutput).coordinate;
      expect(start.longitude, closeTo(9, 1e-9));
    });

    test('ist länger als die Geodäte', () async {
      Future<double> distance(String member) async {
        final output = await runOk('distance_bearing', {
          'member': member,
          'a': 'N 50 0 E 0 0',
          'b': 'N 50 0 E 60 0',
        }) as SectionsOutput;
        return double.parse(output.sections.first.output.copy!);
      }

      expect(
        await distance('rhumbline'),
        greaterThan(await distance('geodetic')),
      );
    });

    test('über den Pol hinaus gibt es kein Ziel', () async {
      final error = await runErr('waypoint_projection', {
        'member': 'rhumbline',
        'start': 'N 80 0 E 9 0',
        'distance': 5000,
        'unit': 'kilometer',
        'bearing': 10,
      });
      expect(error.code, 'error_coordinate_not_found');
    });
  });
}
