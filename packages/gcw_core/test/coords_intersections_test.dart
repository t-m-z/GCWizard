// Schnittpunkte, Kreuzpeilung, Dreieck und Lot. Erwartete Werte aus der alten
// App und ihren Tests, sonst durch Nachmessen am Ergebnis.
import 'package:gcw_core/domain/coordinates/geodesy.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _ellipsoid = Ellipsoid.wgs84;

void main() {
  Map<String, Object?> dec(
    Map<String, String> points, [
    Map<String, Object?> more = const {},
  ]) => {
    for (final MapEntry(key: field, :value) in points.entries) ...{
      field: value,
      points.keys.first == field ? 'format' : '$field.format': 'coords_dec',
    },
    ...more,
  };

  Future<List<Coordinate>> points(
    String id,
    Map<String, Object?> values,
  ) async => switch (((await runOk(
    id,
    values,
  )) as SectionsOutput).sections.first.output) {
    CoordinateOutput(:final coordinate) => [coordinate],
    CoordinateListOutput(:final coordinates) => coordinates,
    final other => throw StateError('$other'),
  };

  void near(
    Coordinate actual,
    double latitude,
    double longitude, [
    double e = 1e-6,
  ]) {
    expect(actual.latitude, closeTo(latitude, e));
    expect(actual.longitude, closeTo(longitude, e));
  }

  double distance(Coordinate a, Coordinate b) =>
      distanceBearing(a, b, _ellipsoid).distance;
  double bearing(Coordinate a, Coordinate b) =>
      distanceBearing(a, b, _ellipsoid).bearingAToB;

  group('Linien', () {
    test('zwei Peilungen', () async {
      const id = 'coords_intersectbearings';
      Map<String, Object?> values(double a, double b) => dec(
        {'a': '50, 8', 'b': '50.1, 8.2'},
        {'bearing_a': a, 'bearing_b': b},
      );
      final point = (await points(id, values(90, 180))).single;
      near(point, 49.99985, 8.2, 1e-4);
      expect(bearing(const Coordinate(50, 8), point), closeTo(90, 1e-6));
      // Der Schnittpunkt darf auch hinter dem Start liegen.
      near((await points(id, values(270, 0))).single, point.latitude, 8.2);
    });

    test('dieselbe Linie -> Fehler', () async {
      final error = await runErr(
        'coords_intersectbearings',
        dec({'a': '10, 8', 'b': '20, 8'}, {'bearing_a': 0, 'bearing_b': 180}),
      );
      expect(error.code, 'error_lines_coincide');
    });

    test('vier Punkte, auch an der Datumsgrenze', () async {
      const id = 'coords_intersectfourpoints';
      final point = (await points(
        id,
        dec({
          'a1': '-1, 179',
          'a2': '1, -179',
          'b1': '1, 179',
          'b2': '-1, -179',
        }),
      )).single;
      expect(point.latitude, closeTo(0, 1e-9));
      expect(point.longitude.abs(), closeTo(180, 1e-9));
      final error = await runErr(
        id,
        dec({'a1': '1, 1', 'a2': '1, 1', 'b1': '1, 2', 'b2': '2, 1'}),
      );
      expect(error.code, 'error_points_equal');
      expect(error.fields['field'], 'a2');
    });

    test('Vorwärtseinschnitt: Werte aus dem Test der alten App', () async {
      final found = await points(
        'coords_intersection',
        dec(
          {
            'a': '47.409333333333336, 8.706033333333334',
            'b': '47.41005, 8.706816666666667',
          },
          {'angle_a': 60, 'angle_b': 60},
        ),
      );
      expect(found, hasLength(2));
      near(found[0], 47.409231, 8.707339, 1e-5);
      near(found[1], 47.410152, 8.705511, 1e-5);
    });
  });

  group('Kreise', () {
    test('zwei Kreise', () async {
      const id = 'coords_intersecttwocircles';
      Future<List<Coordinate>> run(String a, num ra, String b, num rb) =>
          points(id, dec({'a': a, 'b': b}, {'radius_a': ra, 'radius_b': rb}));
      for (final (a, b) in [
        ('50, 8', '50.1, 8.1'),
        ('90, 0', '89.95, 8'), // am Pol
        ('0, 179.95', '0, -179.95'), // Datumsgrenze
      ]) {
        final found = await run(a, 9000, b, 7000);
        expect(found, hasLength(2));
        for (final point in found) {
          Coordinate at(String text) {
            final [lat, lon] = text.split(', ').map(double.parse).toList();
            return Coordinate(lat, lon);
          }

          expect(distance(at(a), point), closeTo(9000, 1e-6));
          expect(distance(at(b), point), closeTo(7000, 1e-6));
        }
      }
      final same = await runErr(
        id,
        dec({'a': '50, 8', 'b': '50, 8'}, {'radius_a': 5, 'radius_b': 5}),
      );
      expect(same.code, 'error_circles_identical');
      final negative = await runErr(
        id,
        dec({'a': '50, 8', 'b': '50, 9'}, {'radius_a': 5, 'radius_b': -5}),
      );
      expect(negative.fields['field'], 'radius_b');
    });

    test('ohne Schnittpunkt bleibt die Karte mit Kreisen und Linie', () async {
      for (final (id, places, numbers, lines) in [
        (
          'coords_intersecttwocircles',
          {'a': '50, 8', 'b': '51, 8'},
          {'radius_a': 1, 'radius_b': 1},
          2,
        ),
        (
          'coords_intersectthreecircles',
          {'a': '50, 8', 'b': '51, 8', 'c': '52, 8'},
          {'radius_a': 1, 'radius_b': 1, 'radius_c': 1},
          3,
        ),
        (
          'coords_intersectbearingcircle',
          {'start': '50, 8', 'center': '51, 8'},
          {'bearing': 90, 'radius': 1000},
          2,
        ),
      ]) {
        final output = await runOk(id, dec(places, numbers));
        final section = (output as SectionsOutput).sections.single;
        expect(section.labelKey, 'intersections.none', reason: id);
        final scene = (section.output as MapOutput).scene;
        expect(scene.points, hasLength(places.length), reason: id);
        expect(scene.lines, hasLength(lines), reason: id);
        expect(output.copy, isNull, reason: id);
      }
    });

    test('Berührung ergibt einen Punkt zwischen den Mittelpunkten', () async {
      const a = Coordinate(50, 8), b = Coordinate(50.1, 8.1);
      final half = distance(a, b) / 2;
      final point = (await points(
        'coords_intersecttwocircles',
        dec(
          {'a': '50, 8', 'b': '50.1, 8.1'},
          {'radius_a': half, 'radius_b': half},
        ),
      )).single;
      expect(distance(a, point), closeTo(half, 1e-5));
      expect(distance(b, point), closeTo(half, 1e-5));
    });

    test('drei Kreise: der gemeinsame Punkt steht oben', () async {
      const target = Coordinate(50.05, 8.05);
      double to(double lat, double lon) =>
          distance(Coordinate(lat, lon), target);
      final output =
          ((await runOk(
                'coords_intersectthreecircles',
                dec(
                  {'a': '50, 8', 'b': '50.1, 8', 'c': '50, 8.2'},
                  {
                    'radius_a': to(50, 8),
                    'radius_b': to(50.1, 8),
                    'radius_c': to(50, 8.2),
                  },
                ),
              )) as SectionsOutput).sections.first.output
              as CoordinateListOutput;
      expect(output.coordinates, hasLength(6));
      for (final point in output.coordinates.take(3)) {
        near(point, 50.05, 8.05);
      }
      expect(output.details!.values.first, '0.0 m');
      expect(output.copy.split('\n'), hasLength(6));
    });

    test('Linie und Kreis', () async {
      const id = 'coords_intersectbearingcircle';
      // Aus dem Test der alten App.
      final found = await points(
        id,
        dec(
          {
            'start': '48.736666666667, 8.004666667',
            'center': '48.7533333333333, 8.020833333333',
          },
          {'bearing': 11.25, 'radius': 2000},
        ),
      );
      expect(found, hasLength(2));
      near(found[0], 48.738596, 8.005247);
      near(found[1], 48.770895, 8.014967);
      // Hier lieferte die alte App zweimal denselben Punkt.
      const center = Coordinate(81.359503, -55.983477);
      final arctic = await points(
        id,
        dec(
          {'start': '81.388956, -56.027471', 'center': '81.359503, -55.983477'},
          {'bearing': 238.91185522415833, 'radius': 3915.3844399358127},
        ),
      );
      expect(arctic, hasLength(2));
      expect(distance(arctic[0], arctic[1]), greaterThan(1000));
      for (final point in arctic) {
        expect(distance(center, point), closeTo(3915.38444, 1e-4));
      }
    });
  });

  group('Kreuzpeilung', () {
    const id = 'coords_crossbearing';
    test('findet den Standort, auch über Nord und weit weg', () async {
      const a = Coordinate(50.1, 8.1), b = Coordinate(50.2, 7.9);
      for (final position in const [
        Coordinate(50, 8),
        Coordinate(50.0, 8.1), // a genau im Norden
        Coordinate(45, 20),
        Coordinate(-30, 60),
      ]) {
        final point = (await points(
          id,
          dec(
            {'a': '50.1, 8.1', 'b': '50.2, 7.9'},
            {
              'bearing_a': bearing(position, a),
              'bearing_b': bearing(position, b),
            },
          ),
        )).single;
        expect(distance(position, point), lessThan(0.1));
      }
    });

    test('gleiche Punkte -> Fehler', () async {
      final error = await runErr(
        id,
        dec({'a': '1, 1', 'b': '1, 1'}, {'bearing_a': 1, 'bearing_b': 2}),
      );
      expect(error.code, 'error_points_equal');
    });
  });

  test('Gleichseitiges Dreieck', () async {
    const a = Coordinate(50, 8), b = Coordinate(51, 10);
    final found = await points(
      'coords_equilateraltriangle',
      dec({'a': '50, 8', 'b': '51, 10'}),
    );
    expect(found, hasLength(2));
    for (final corner in found) {
      expect(distance(a, corner), closeTo(distance(a, b), 1e-6));
      expect(distance(b, corner), closeTo(distance(a, b), 1e-6));
    }
  });

  group('Lot', () {
    test('steht senkrecht, beide Eingabearten gleich', () async {
      const start = Coordinate(50, 8), end = Coordinate(51, 10);
      const point = Coordinate(50.7, 8.4);
      final two = (await points(
        'coords_orthogonalprojection_twopoints',
        dec({'point': '50.7, 8.4', 'start': '50, 8', 'end': '51, 10'}),
      )).single;
      final angle = (bearing(two, point) - bearing(two, end)) % 180;
      expect(angle, closeTo(90, 1e-6));
      final one = (await points(
        'coords_orthogonalprojection_bearing',
        dec(
          {'point': '50.7, 8.4', 'start': '50, 8'},
          {'bearing': bearing(start, end)},
        ),
      )).single;
      expect(distance(one, two), lessThan(1e-6));
    });

    test('Punkt auf der Linie und hinter dem Start', () async {
      const id = 'coords_orthogonalprojection_bearing';
      near(
        (await points(
          id,
          dec({'point': '10, 8', 'start': '20, 8'}, {'bearing': 0}),
        )).single,
        10,
        8,
      );
    });
  });
}
