// Antipode, DMM-Offset, Mittelpunkte, Schwerpunkte, Linien- und
// Winkelabschnitte. Erwartete Werte aus der alten App und ihren Tests.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Map<String, Object?> dec(Map<String, String> points) => {
    for (final MapEntry(key: field, :value) in points.entries) ...{
      field: value,
      points.keys.first == field ? 'format' : '$field.format': 'coords_dec',
    },
  };

  Future<List<ToolOutput>> sections(
    String id,
    Map<String, Object?> values,
  ) async => [
    for (final section
        in ((await runOk(id, values)) as SectionsOutput).sections)
      section.output,
  ];

  void near(
    ToolOutput output,
    double latitude,
    double longitude, [
    double e = 1e-6,
  ]) {
    final coordinate = (output as CoordinateOutput).coordinate;
    expect(coordinate.latitude, closeTo(latitude, e));
    expect(coordinate.longitude, closeTo(longitude, e));
  }

  test('Antipode', () async {
    for (final (input, lat, lon) in [
      ('50.5, 8.25', -50.5, -171.75),
      ('-10, -20', 10.0, 160.0),
      ('0, 0', 0.0, 180.0),
    ]) {
      final output = await sections(
        'coords_antipodes',
        dec({'coordinate': input}),
      );
      near(output.first, lat, lon);
      expect((output.last as MapOutput).scene.points, hasLength(2));
    }
  });

  test('DMM-Offset zählt vom Betrag der Minuten', () async {
    Future<ToolOutput> end(String start, int lat, int lon) async =>
        (await sections('coords_dmmoffset', {
          ...dec({'start': start}),
          'latitude': lat,
          'longitude': lon,
        })).first;
    near(await end('50, 8', 600, -1200), 50.01, 7.98);
    near(await end('-50, -8', 600, -1200), -50.01, -7.98);
    near(await end('0, 179.999', 0, 120), 0, -179.999);
  });

  test('Mittelpunkt von zwei Koordinaten', () async {
    final output = await sections('coords_centertwopoints', {
      ...dec({'a': '0, 179', 'b': '0, -179'}),
      'unit': 'kilometer',
    });
    near(output.first, 0, 180);
    expect(output[1].copy, '111.31949079');
    expect(output[1].display, '111.3195 km');
  });

  group('Mittelpunkt von drei Koordinaten', () {
    Future<void> center(
      String a,
      String b,
      String c,
      double lat,
      double lon,
      double radius,
    ) async {
      final output = await sections(
        'coords_centerthreepoints',
        dec({'a': a, 'b': b, 'c': c}),
      );
      near(output.first, lat, lon, 1e-5);
      expect(double.parse(output[1].copy!), closeTo(radius, 0.01));
    }

    test('Werte aus den Tests der alten App', () async {
      await center(
        '1, 1',
        '2, 2',
        '3, 3',
        45.296962764149036,
        -86.77768513489207,
        9757529.044598734,
      );
      await center(
        '0, 0',
        '0, 3',
        '4, 0',
        1.999335031770143,
        1.5,
        277029.5775555354,
      );
      await center(
        '38.6354371601, -42.330168972',
        '55.8881704836, 22.3103825218',
        '-12.3483461684, 12.8507896202',
        22.64930970170015,
        -2.1015397981253727,
        4200906.419948776,
      );
      await center(
        '50.269379, 8.383377',
        '50.263548, 8.389584',
        '50.262632, 8.372956',
        50.264123796723936,
        8.38113136386326,
        606.0888202459223,
      );
    });

    test('an der Datumsgrenze auf der richtigen Seite der Erde', () async {
      await center(
        '1, 179',
        '-1, 179.5',
        '0, -179',
        0.1457400157,
        179.8252524938,
        131761.3473,
      );
    });

    test('gleiche Punkte', () async {
      await center('1, 1', '1, 1', '1, 1', 1, 1, 0);
      final two = await sections(
        'coords_centertwopoints',
        dec({'a': '1, 1', 'b': '2, 5'}),
      );
      final three = await sections(
        'coords_centerthreepoints',
        dec({'a': '1, 1', 'b': '2, 5', 'c': '1, 1'}),
      );
      expect(three[0].copy, two[0].copy);
      expect(three[1].copy, two[1].copy);
    });
  });

  group('Schwerpunkte', () {
    const points =
        '34.088869, 33.3238855\n\n68.3433821667, 5.3754655667\n'
        '54.3917007667, -11.53589395';
    const dateLine =
        '34.088869, -146.6761145\n68.3433821667, -174.6245344333\n'
        '54.3917007667, 168.46410605';

    Future<ToolOutput> centroid(String id, String points) async =>
        (await sections(id, {'coordinates': points})).first;

    test('arithmetisches Mittel', () async {
      const id = 'coords_centroid';
      near(await centroid(id, points), 52.274651, 9.054486);
      near(await centroid(id, dateLine), 52.274651, -170.945514);
      near(await centroid(id, '7, 8'), 7, 8);
      // Die alte App kam hier auf 85° West.
      near(await centroid(id, '20, 80\n30, 110'), 25, 95);
    });

    test('Schwerpunkt', () async {
      const id = 'coords_centroid_centerofgravity';
      near(await centroid(id, points), 54.017923, 12.893674);
      near(await centroid(id, dateLine), 54.017923, -167.106326);
    });

    test('Fehler und leere Eingabe', () async {
      for (final id in ['coords_centroid', 'coords_centroid_centerofgravity']) {
        final line = await runErr(id, {'coordinates': '1, 2\nkein Ort'});
        expect(line.code, 'error_coordinate_line');
        expect(line.fields['line'], 'kein Ort');
        // Eine zweite Koordinate in der Zeile fällt nicht unbemerkt weg.
        final two = await runErr(id, {'coordinates': '1.5, 2.5 3.5, 4.5'});
        expect(two.code, 'error_coordinate_line');
        final balanced = await runErr(id, {'coordinates': '0, 0\n0, 180'});
        expect(balanced.code, 'error_coordinates_balanced');
      }
    });

    test('jede Zeile darf ein anderes Format haben', () async {
      near(
        await centroid('coords_centroid', 'N 50 30.0 E 008 00.0\n51.5, 9'),
        51,
        8.5,
      );
      near(
        await centroid('coords_centroid', 'N 50° 30\' 36" E 8° 15\' 0"'),
        50.51,
        8.25,
      );
      near(
        await centroid('coords_centroid', "N 50° 30.600' E 008° 15.000'"),
        50.51,
        8.25,
      );
      near(
        await centroid('coords_centroid', '32 U 500000 5540000'),
        50.012,
        9,
        1e-2,
      );
    });
  });

  test('Linienabschnitte', () async {
    final output = await sections('coords_segmentline', {
      ...dec({'start': '0, 0', 'end': '0, 4'}),
      'segments': 4,
    });
    expect(output[0].display, '111319.4908 m');
    final points = (output[1] as CoordinateListOutput).coordinates;
    expect([for (final p in points) p.longitude.round()], [1, 2, 3]);
    expect(output[1].copy!.split('\n'), hasLength(3));
    final map = (output[2] as MapOutput).scene;
    expect([for (final p in map.points) p.number], [null, 1, 2, 3, null]);
  });

  group('Winkelabschnitte', () {
    Map<String, Object?> values(String bearing1, String bearing2, int n) => {
      ...dec({'start': '0, 0'}),
      'bearing_1': bearing1,
      'bearing_2': bearing2,
      'segments': n,
      'distance': 1000,
    };

    Future<List<ToolOutput>> run(String b1, String b2, int n) =>
        sections('coords_segmentbearings', values(b1, b2, n));

    test('Winkel im Uhrzeigersinn, auch über Nord', () async {
      expect((await run('10', '100', 3)).first.display, '30.0°');
      expect((await run('350°', '10,5', 1)).first.display, '20.5°');
      expect((await run('90', '90', 4)).first.display, '90.0°');
    });

    test('Koordinate statt Peilung', () async {
      final output = await run('1, 0', '0, 1', 2);
      expect(output.first.display, '45.0°');
      final point = (output[1] as CoordinateListOutput).coordinates.single;
      expect(point.latitude, closeTo(0.0064, 1e-4));
      expect(point.longitude, closeTo(0.0064, 1e-4));
      // Die Karte zeigt die eingegebene Koordinate selbst.
      expect((output[2] as MapOutput).scene.points[1].coordinate.latitude, 1);
    });

    test('ein Abschnitt hat keine Teilpunkte', () async {
      expect(await run('0', '90', 1), hasLength(2));
    });

    test('Fehler am Feld', () async {
      final side = await runErr(
        'coords_segmentbearings',
        values('10', 'nichts', 2),
      );
      expect(side.code, 'error_segmentbearings_side');
      expect(side.fields['field'], 'bearing_2');
      final negative = await runErr('coords_segmentbearings', {
        ...values('10', '20', 2),
        'distance': -1,
      });
      expect(negative.fields['field'], 'distance');
    });
  });
}
