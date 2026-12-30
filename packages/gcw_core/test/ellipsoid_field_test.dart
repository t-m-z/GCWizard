// Ellipsoid der Koordinaten-Tools (`ellipsoidField`). Die Zahlen stammen aus
// der alten App (4.0.0).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _cases = [
  (
    ellipsoid: 'Bessel 1841',
    distance: 505855.0625344492,
    end: (53.13082561616386, 14.45656818988714),
    utm: '33 U 391404.0164 5817256.0764',
  ),
  (
    ellipsoid: 'coords_ellipsoid_moon',
    distance: 137862.43915036356,
    end: (54.76613164955418, 17.439879484803548),
    utm: '33 U 470454.9986 1589201.6943',
  ),
  (
    ellipsoid: '6370000 / 250.5',
    distance: 505210.00664875656,
    end: (53.13159608956421, 14.457374152712855),
    utm: '33 U 391485.5984 5805618.448',
  ),
];

Future<Coordinate> _project(Map<String, Object?> values) async {
  final output = await runOk('waypoint_projection', {
    'member': 'geodetic',
    'distance': 100000.0,
    'bearing': 45.0,
    ...values,
  });
  return ((output as SectionsOutput).sections.first.output as CoordinateOutput)
      .coordinate;
}

void main() {
  test('Lesen: Name, eigene Werte, Unsinn', () {
    expect(Ellipsoid.tryParse('WGS84'), Ellipsoid.wgs84);
    final own = Ellipsoid.tryParse(' 6378137,5/298,25 ')!;
    expect((own.a, own.invf, own.isKnown), (6378137.5, 298.25, false));
    expect(Ellipsoid.tryParse(own.name)!.a, own.a);
    for (final text in [
      '', '/', '6378137', '6378137 / 2', '0 / 300', '1/2/3', //
      'NaN / 300', '6378137 / Infinity',
    ]) {
      expect(Ellipsoid.tryParse(text), isNull, reason: text);
    }
  });

  for (final c in _cases) {
    test('wie die alte App: ${c.ellipsoid}', () async {
      final distance = await runOk('distance_bearing', {
        'member': 'geodetic',
        'a': '52.5 13.4',
        'format': 'coords_dec',
        'b': '48.1 11.6',
        'b.format': 'coords_dec',
        'ellipsoid': c.ellipsoid,
      });
      final first = (distance as SectionsOutput).sections.first.output;
      expect(double.parse(first.copy!), closeTo(c.distance, 1e-6));

      final end = await _project({
        'start': '52.5 13.4',
        'format': 'coords_dec',
        'ellipsoid': c.ellipsoid,
      });
      expect(end.latitude, closeTo(c.end.$1, 1e-9));
      expect(end.longitude, closeTo(c.end.$2, 1e-9));

      // Auch das Lesen von UTM hängt am Ellipsoid.
      final fromUtm = await _project({
        'start': c.utm,
        'format': 'coords_utm',
        'ellipsoid': c.ellipsoid,
      });
      expect(fromUtm.latitude, closeTo(c.end.$1, 1e-7));
      expect(fromUtm.longitude, closeTo(c.end.$2, 1e-7));
    });
  }

  test('Alle Koordinaten-Tools haben das Feld, Fehler nennt es', () async {
    const without = {'coords_ellipsoidtransform', 'coords_openmap'};
    for (final entry in toolDefinitions) {
      if (entry.category != 'coords' || without.contains(entry.id)) continue;
      final fields = entry.body.fields;
      if (!fields.any(
        (f) => f.kind is CoordinateFieldKind || f.kind is TextFieldKind,
      ))
        continue;
      expect(fields, contains(ellipsoidField), reason: entry.id);
    }
    final error = await runErr('coords_antipodes', {
      for (final field
          in toolDefinitions
              .firstWhere((d) => d.id == 'coords_antipodes')
              .body
              .fields)
        if (field.kind is CoordinateFieldKind) field.id: '1 2',
      'format': 'coords_dec',
      'ellipsoid': 'Kugel',
    });
    expect(
      (error.code, error.fields['field']),
      ('error_ellipsoid', 'ellipsoid'),
    );
  });

  test('toMap schreibt den Text zurück', () {
    final values = validateValues(
      const [ellipsoidField],
      {'ellipsoid': 'Bessel 1841'},
      catalogs: catalogs,
    );
    expect((values as Ok<FieldValues>).value.toMap(), {
      'ellipsoid': 'Bessel 1841',
    });
  });
}
