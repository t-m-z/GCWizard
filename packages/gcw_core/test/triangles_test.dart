// Dreiecke aus Koordinaten. Erwartete Werte aus der alten App und ihren Tests,
// sonst durch Nachmessen am Ergebnis.
import 'dart:math';

import 'package:gcw_core/domain/coordinates/geodesy.dart';
import 'package:gcw_core/domain/coordinates/geographic_lib.dart';
import 'package:gcw_core/domain/coordinates/intersections.dart';
import 'package:gcw_core/domain/triangles/triangle.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _ellipsoid = Ellipsoid.wgs84;

typedef _Corners = List<(double, double)>;

void main() {
  Map<String, Object?> values(_Corners corners) => {
    for (final (i, (latitude, longitude)) in corners.indexed) ...{
      'abc'[i]: '$latitude, $longitude',
      i == 0 ? 'format' : '${'abc'[i]}.format': 'coords_dec',
    },
  };

  EllipsoidTriangle triangle(_Corners corners) {
    final [a, b, c] = [for (final (lat, lon) in corners) Coordinate(lat, lon)];
    return EllipsoidTriangle(a, b, c, _ellipsoid);
  }

  Future<List<ToolOutput>> outputs(String id, _Corners corners) async => [
    for (final section
        in ((await runOk(id, values(corners))) as SectionsOutput).sections)
      section.output,
  ];

  void near(Coordinate? actual, (double, double) expected, [double e = 1e-6]) {
    expect(actual!.latitude, closeTo(expected.$1, e));
    expect(actual.longitude, closeTo(expected.$2, e));
  }

  double distance(Coordinate a, Coordinate b) =>
      distanceBearing(a, b, _ellipsoid).distance;

  const small = [(50.0, 8.0), (50.01, 8.0), (50.0, 8.02)];
  const slim = [(40.0, 9.0), (42.0, 9.0), (38.0, 8.0)];
  const large = [(39.0, 5.0), (43.0, 85.0), (38.0, 172.0)];
  _Corners turned(_Corners t) => [t[0], t[2], t[1]];

  group('Fläche', () {
    test('Vieleck gegen und im Uhrzeigersinn', () {
      const whole = 510065621724088.44;
      const pole = [Coordinate(0, 0), Coordinate(0, 90), Coordinate(90, 0)];
      expect(polygonArea(pole, _ellipsoid), closeTo(whole / 8, 1));
      expect(
        polygonArea(pole.reversed.toList(), _ellipsoid),
        closeTo(-whole / 8, 1),
      );
      // Um den Pol herum und über die Datumsgrenze.
      const cap = [
        Coordinate(89.999, 0),
        Coordinate(89.999, 120),
        Coordinate(89.999, -120),
      ];
      expect(polygonArea(cap, _ellipsoid), closeTo(16206.2, 0.1));
      const dateLine = [
        Coordinate(0, 179),
        Coordinate(0, -179),
        Coordinate(1, 180),
      ];
      const same = [Coordinate(0, 9), Coordinate(0, 11), Coordinate(1, 10)];
      expect(
        polygonArea(dateLine, _ellipsoid),
        closeTo(polygonArea(same, _ellipsoid), 1e-1),
      );
    });

    test('das Tool rechnet in Einheiten um', () async {
      final [area, map] = await outputs('triangle_area', small);
      expect(map, isA<MapOutput>());
      expect((area as TextOutput).display, endsWith(' m²'));
      final result = await runOk('triangle_area', {
        ...values(turned(small)),
        'unit': 'square_kilometer',
      });
      final km = (result as SectionsOutput).sections.first.output as TextOutput;
      expect(double.parse(km.value), closeTo(0.797, 0.001));
      expect(
        double.parse(area.value),
        closeTo(double.parse(km.value) * 1e6, 0.1),
      );
    });

    test('kein Dreieck', () async {
      for (final corners in const [
        [(50.0, 8.0), (50.0, 8.0), (51.0, 8.0)],
        [(50.0, 8.0), (51.0, 8.0), (52.0, 8.0)],
      ]) {
        final error = await runErr('triangle_area', values(corners));
        expect(error.code, 'error_triangle_invalid');
      }
    });
  });

  group('Kreise', () {
    for (final corners in [small, slim, large, turned(small), turned(large)]) {
      test('berühren alle Seiten: $corners', () {
        final t = triangle(corners);
        final EllipsoidTriangle(:a, :b, :c) = t;
        final lines = [
          for (final (from, to) in [(a, b), (b, c), (c, a)])
            (
              start: from,
              bearing: distanceBearing(from, to, _ellipsoid).bearingAToB,
            ),
        ];
        final circles = [t.incircle, ...t.excircles];
        for (final (i, circle) in circles.indexed) {
          final (:center, :radius, :touchpoints) = circle!;
          final signed = [
            for (final line in lines) signedDistance(center, line, _ellipsoid),
          ];
          for (final (side, value) in signed.indexed) {
            expect(value.abs(), closeTo(radius, 1e-4));
            expect(distance(center, touchpoints[side]), closeTo(radius, 1e-4));
            // Der Inkreis liegt bei allen Seiten auf derselben Seite, ein
            // Ankreis nur bei seiner eigenen auf der anderen.
            final own = i > 0 && side == [1, 2, 0][i - 1];
            expect(
              value.sign,
              t.insideSign * (own ? -1 : 1),
              reason: 'Kreis $i, Seite $side',
            );
          }
        }
      });
    }

    test('Werte der alten App', () {
      final circle = triangle(large).incircle!;
      near(circle.center, (63.611256, 84.00377));
      expect(circle.radius, closeTo(2035572.1968814945, 1e-3));
      final excircle = triangle(large).excircles[1]!;
      near(excircle.center, (36.74714, -93.456312));
      expect(excircle.radius, closeTo(6829311.4953609025, 1e-3));
    });

    test('Umkreis', () async {
      final [center, radius, _] = await outputs(
        'triangle_point_circumcircle',
        slim,
      );
      for (final corner in triangle(slim).corners) {
        expect(
          distance(corner, (center as CoordinateOutput).coordinate),
          closeTo(double.parse((radius as TextOutput).value), 1e-2),
        );
      }
    });

    test('Ausgabe', () async {
      final incircle = await outputs('triangle_point_incircle', small);
      expect(incircle.map((o) => o.runtimeType), [
        CoordinateOutput,
        TextOutput,
        CoordinateListOutput,
        MapOutput,
      ]);
      final [centers, own, extended, _] = await outputs(
        'triangle_point_excircles',
        small,
      );
      expect((centers as CoordinateListOutput).coordinates, hasLength(3));
      expect((own as CoordinateListOutput).details!.values, ['BC', 'CA', 'AB']);
      expect((extended as CoordinateListOutput).details!.values, [
        '1, AB',
        '1, CA',
        '2, AB',
        '2, BC',
        '3, BC',
        '3, CA',
      ]);
      // Der echte Berührpunkt liegt zwischen den Ecken B und C.
      final t = triangle(small);
      final touch = own.coordinates.first;
      expect(
        distance(t.b, touch) + distance(touch, t.c),
        closeTo(distance(t.b, t.c), 1e-3),
      );
    });

    test('Ecken gegenüber auf der Erde', () async {
      const corners = [(0.0, 0.0), (0.0, 180.0), (1.0, 1.0)];
      for (final id in [
        'triangle_point_incircle',
        'triangle_point_excircles',
      ]) {
        final error = await runErr(id, values(corners));
        expect(error.code, 'error_triangle_no_result');
      }
    });
  });

  group('Punkte', () {
    test('Seitenmitten', () async {
      final [midpoints, _] = await outputs(
        'triangle_point_sidesmidpoint',
        slim,
      );
      final t = triangle(slim);
      final points = (midpoints as CoordinateListOutput).coordinates;
      for (final (i, (from, to)) in [
        (t.a, t.b),
        (t.b, t.c),
        (t.c, t.a),
      ].indexed) {
        final half = distance(from, to) / 2;
        expect(distance(from, points[i]), closeTo(half, 1e-5));
        expect(distance(to, points[i]), closeTo(half, 1e-5));
      }
    });

    test('Schwerpunkt', () async {
      final [center, _] = await outputs(
        'triangle_point_centerofgravity',
        const [(0.0, 179.0), (0.0, -179.0), (0.003, 180.0)],
      );
      near((center as CoordinateOutput).coordinate, (0.001, 180), 1e-5);
    });

    test('Höhenschnittpunkt', () async {
      for (final (corners, expected) in const [
        (
          [(1.0, 1.0), (2.0, 2.0), (3.0, 3.0)],
          (-45.16887509073954, 88.27092226675343),
        ),
        ([(0.0, 0.0), (0.0, 3.0), (4.0, 0.0)], (0.0, 0.0)),
        (slim, (37.33304882055586, 21.532742320137512)),
      ]) {
        for (final order in [corners, turned(corners)]) {
          final [point, _, _] = await outputs(
            'triangle_point_orthocenter',
            order,
          );
          near((point as CoordinateOutput).coordinate, expected, 1e-4);
        }
      }
    });

    test('Höhenschnittpunkt am Pol', () {
      final point = triangle(const [
        (89.999, 0.0),
        (89.999, 120.0),
        (89.999, -120.0),
      ]).orthocenter!;
      expect(point.point.latitude, closeTo(90, 1e-9));
    });

    test('Napoleon-Punkte hängen nicht von der Reihenfolge ab', () async {
      for (final (corners, outer, inner) in const [
        (
          [(0.0, 0.0), (0.0, 3.0), (4.0, 0.0)],
          (1.0017633038742462, 0.923838893744496),
          (2.4196373548673815, 0.7587605025686457),
        ),
        (
          slim,
          (39.98307901648059, 9.146762265852246),
          (40.186579294479365, 8.171469831092255),
        ),
      ]) {
        for (final order in [corners, turned(corners)]) {
          final [first, _, second, _, _] = await outputs(
            'triangle_point_napoleon',
            order,
          );
          near((first as CoordinateOutput).coordinate, outer);
          near((second as CoordinateOutput).coordinate, inner);
        }
      }
    });

    test('in der Ebene: äußere Dreiecke liegen außen', () {
      // Gleichseitig: Der erste Napoleon-Punkt ist der Schwerpunkt.
      final t = triangle([
        for (final angle in [90, 210, 330])
          (0.01 * sin(angle * pi / 180), 0.01 * cos(angle * pi / 180)),
      ]);
      near(t.napoleon(outer: true)!.point, (0, 0), 1e-4);
    });
  });
}
