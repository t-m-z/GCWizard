/// Dreiecksgeometrie in der Ebene. Die Punkte sind über ihre geometrische
/// Bedeutung geprüft, nicht über die Formeln.
library;

import 'dart:math';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/triangle_euclidic/logic/given_values.dart';
import 'package:gcw_core/tools/science/triangle_euclidic/logic/triangle.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Matcher _near(num value, [double tolerance = 1e-6]) =>
    closeTo(value, tolerance);

void _expectPoint(Point? actual, Point expected, [String? reason]) {
  expect(actual!.$1, _near(expected.$1), reason: reason);
  expect(actual.$2, _near(expected.$2), reason: reason);
}

double _angle(Point at, Point p, Point q) {
  final (x, y) = at;
  final a = (p.$1 - x, p.$2 - y), b = (q.$1 - x, q.$2 - y);
  return atan2((a.$1 * b.$2 - a.$2 * b.$1).abs(), a.$1 * b.$1 + a.$2 * b.$2) *
      180 /
      pi;
}

Point _meet(Point a, Point b, Point c, Point d) {
  final rx = b.$1 - a.$1, ry = b.$2 - a.$2;
  final sx = d.$1 - c.$1, sy = d.$2 - c.$2;
  final t = ((c.$1 - a.$1) * sy - (c.$2 - a.$2) * sx) / (rx * sy - ry * sx);
  return (a.$1 + t * rx, a.$2 + t * ry);
}

/// Spitze des gleichseitigen Dreiecks über [p][q], auf der anderen Seite von
/// [inside] oder auf derselben.
Point _apex(Point p, Point q, Point inside, {required bool outward}) {
  Point turned(double sign) {
    final dx = q.$1 - p.$1, dy = q.$2 - p.$2, s = sqrt(3) / 2 * sign;
    return (p.$1 + dx / 2 - s * dy, p.$2 + dy / 2 + s * dx);
  }

  final first = turned(1), second = turned(-1);
  final far = distanceOf(first, inside) > distanceOf(second, inside);
  return far == outward ? first : second;
}

Point _middle(List<Point> points) => (
  points.map((p) => p.$1).reduce((a, b) => a + b) / points.length,
  points.map((p) => p.$2).reduce((a, b) => a + b) / points.length,
);

void main() {
  const a = (1.0, 2.0), b = (8.0, 1.0), c = (3.0, 7.0);
  final triangle = Triangle.of(a, b, c)!;
  Point x(int n) => triangle.centers[n - 1]!;

  group('Punkte X1 bis X22', () {
    test('Inkreis, Schwerpunkt, Umkreis, Höhen', () {
      final (p, q, r) = triangle.incircleTouches;
      for (final touch in [p, q, r]) {
        expect(distanceOf(x(1), touch), _near(triangle.incircle.radius));
      }
      _expectPoint(x(2), _middle([a, b, c]));
      expect(distanceOf(x(3), a), _near(distanceOf(x(3), b)));
      expect(distanceOf(x(3), a), _near(distanceOf(x(3), c)));
      final (footA, footB, _) = triangle.altitudeFeet;
      _expectPoint(x(4), _meet(a, footA, b, footB));
      _expectPoint(x(5), _middle([x(3), x(4)]));
    });

    test('Lemoine: Spiegelbild der Seitenhalbierenden', () {
      final (midA, midB, _) = triangle.midpoints;
      expect(_angle(a, b, x(6)), _near(_angle(a, c, midA)));
      expect(_angle(b, c, x(6)), _near(_angle(b, a, midB)));
    });

    test('Gergonne, Nagel, Mittenpunkt, Spieker', () {
      final (inA, inB, _) = triangle.incircleTouches;
      _expectPoint(x(7), _meet(a, inA, b, inB));
      final (exA, exB, _) = triangle.excircleTouches;
      _expectPoint(x(8), _meet(a, exA, b, exB));
      final (midA, midB, midC) = triangle.midpoints;
      final (circleA, circleB, _) = triangle.excircles;
      _expectPoint(x(9), _meet(circleA.center, midA, circleB.center, midB));
      _expectPoint(x(10), Triangle.of(midA, midB, midC)!.incircle.center);
    });

    test('Feuerbach: Feuerbachkreis berührt In- und Ankreise', () {
      final nine = triangle.ninePointCircle;
      expect(distanceOf(x(11), x(1)), _near(triangle.incircle.radius));
      expect(distanceOf(x(11), nine.center), _near(nine.radius));
      final (p, q, r) = triangle.ninePointTouches;
      final (exA, exB, exC) = triangle.excircles;
      for (final (touch, circle) in [(p, exA), (q, exB), (r, exC)]) {
        expect(distanceOf(touch, circle.center), _near(circle.radius));
        expect(distanceOf(touch, nine.center), _near(nine.radius));
      }
      // X12 teilt X1–X5 außen wie X11 innen, und umgekehrt.
      expect(
        distanceOf(x(12), x(1)) / distanceOf(x(12), x(5)),
        _near(distanceOf(x(11), x(1)) / distanceOf(x(11), x(5))),
      );
    });

    test('Fermat und Napoleon über gleichseitigen Dreiecken', () {
      expect(_angle(x(13), a, b), _near(120));
      expect(_angle(x(13), b, c), _near(120));
      for (final (outward, fermat, napoleon) in [
        (true, 13, 17),
        (false, 14, 18),
      ]) {
        final onA = _apex(b, c, a, outward: outward);
        final onB = _apex(c, a, b, outward: outward);
        _expectPoint(x(fermat), _meet(a, onA, b, onB), 'X$fermat');
        _expectPoint(
          x(napoleon),
          _meet(a, _middle([b, c, onA]), b, _middle([c, a, onB])),
          'X$napoleon',
        );
      }
    });

    test('isodynamische Punkte: a·PA = b·PB = c·PC', () {
      for (final n in [15, 16]) {
        final p = x(n);
        final product = triangle.a * distanceOf(p, a);
        expect(triangle.b * distanceOf(p, b), _near(product), reason: 'X$n');
        expect(triangle.c * distanceOf(p, c), _near(product), reason: 'X$n');
      }
      expect(distanceOf(x(15), x(3)), lessThan(triangle.circumcircle.radius));
    });

    test('Clawson: gemeinsame Mitte zweier ähnlicher Dreiecke', () {
      // Tangenten des Inkreises, gespiegelt an den Verbindungen der
      // Ankreismitten, bilden das Dreieck der äußeren Tangenten.
      final (exA, exB, exC) = triangle.excircles;
      Point mirror(Point p, Point q, Point r) {
        final dx = r.$1 - q.$1, dy = r.$2 - q.$2;
        final t =
            ((p.$1 - q.$1) * dx + (p.$2 - q.$2) * dy) / (dx * dx + dy * dy);
        return (2 * (q.$1 + t * dx) - p.$1, 2 * (q.$2 + t * dy) - p.$2);
      }

      // Seite gegenüber A: Spiegelbild von BC an der Linie der Ankreise B, C.
      final sides = [
        for (final (p, q, u, v) in [
          (b, c, exB.center, exC.center),
          (c, a, exC.center, exA.center),
          (a, b, exA.center, exB.center),
        ])
          (mirror(p, u, v), mirror(q, u, v)),
      ];
      Point corner(int i, int k) =>
          _meet(sides[i].$1, sides[i].$2, sides[k].$1, sides[k].$2);
      final (footA, footB, _) = triangle.altitudeFeet;
      _expectPoint(x(19), _meet(corner(1, 2), footA, corner(2, 0), footB));
    });

    test('De Longchamps, Schiffler, Exeter', () {
      _expectPoint(x(20), (2 * x(3).$1 - x(4).$1, 2 * x(3).$2 - x(4).$2));
      // Schiffler: Eulersche Geraden von ABC und BCI.
      final small = Triangle.of(b, c, x(1))!;
      _expectPoint(
        x(21),
        _meet(x(2), x(3), small.centers[1]!, small.centers[2]!),
      );
      // Exeter: Seitenhalbierende bis zum Umkreis, von dort zu den Ecken des
      // Tangentendreiecks.
      final (midA, midB, _) = triangle.midpoints;
      Point onCircle(Point from, Point to) {
        final foot = Triangle.of(from, to, x(3))!.altitudeFeet.$3;
        return (2 * foot.$1 - from.$1, 2 * foot.$2 - from.$2);
      }

      Point pole(Point p, Point q) {
        final mid = _middle([p, q]);
        final r = triangle.circumcircle.radius;
        final part = r * r / pow(distanceOf(x(3), mid), 2);
        return (
          x(3).$1 + (mid.$1 - x(3).$1) * part,
          x(3).$2 + (mid.$2 - x(3).$2) * part,
        );
      }

      _expectPoint(
        x(22),
        _meet(pole(b, c), onCircle(a, midA), pole(c, a), onCircle(b, midB)),
      );
    });

    test('verschieben und Ecken tauschen ändert nur den Ort', () {
      final moved = Triangle.of((101, 52), (108, 51), (103, 57))!;
      final turned = Triangle.of(c, b, a)!;
      for (var n = 1; n <= 22; n++) {
        final p = x(n);
        _expectPoint(moved.centers[n - 1], (p.$1 + 100, p.$2 + 50), 'X$n');
        _expectPoint(turned.centers[n - 1], p, 'X$n');
      }
    });

    test('rechtwinklig: Höhenschnittpunkt und Clawson in der Ecke', () {
      final right = Triangle.of((0, 0), (4, 0), (0, 3))!;
      _expectPoint(right.centers[3], (0, 0));
      _expectPoint(right.centers[18], (0, 0));
      _expectPoint(right.centers[19], (4, 3));
      expect(right.centers, everyElement(isNotNull));
      expect(right.widest, 0);
    });

    test('gleichseitig: drei Punkte gibt es nicht', () {
      final [even] = trianglesOf(a: 5, b: 5, c: 5);
      expect(even.equilateral, isTrue);
      expect([
        for (final (i, center) in even.centers.indexed)
          if (center == null) i + 1,
      ], containsAll([11, 14, 16]));
      for (final n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13, 15, 17, 20]) {
        _expectPoint(even.centers[n - 1], even.centers[1]!, 'X$n');
      }
    });
  });

  group('aus Seiten und Winkeln', () {
    test('jede Auswahl von drei Werten führt zum selben Dreieck', () {
      final (alpha, beta, gamma) = triangle.angles;
      final all = [triangle.a, triangle.b, triangle.c, alpha, beta, gamma];
      for (var bits = 0; bits < 64; bits++) {
        final chosen = [for (var i = 0; i < 6; i++) bits >> i & 1 == 1];
        if (chosen.where((on) => on).length != 3 || bits & 7 == 0) continue;
        double? pick(int i) => chosen[i] ? all[i] : null;
        final found = trianglesOf(
          a: pick(0),
          b: pick(1),
          c: pick(2),
          alpha: pick(3),
          beta: pick(4),
          gamma: pick(5),
        );
        expect(
          found.any(
            (t) =>
                (t.a - triangle.a).abs() < 1e-6 &&
                (t.b - triangle.b).abs() < 1e-6 &&
                (t.c - triangle.c).abs() < 1e-6,
          ),
          isTrue,
          reason: '$chosen',
        );
      }
    });

    test('zwei Lösungen, eine, keine', () {
      final two = trianglesOf(b: 5, c: 8, beta: 30);
      expect(two, hasLength(2));
      expect(two[0].angles.$3, _near(53.1301, 1e-3));
      expect(two[1].angles.$3, _near(126.8699, 1e-3));
      expect(trianglesOf(b: 4, c: 8, beta: 30), hasLength(1));
      expect(trianglesOf(b: 9, c: 8, beta: 30), hasLength(1));
      expect(trianglesOf(b: 3, c: 8, beta: 30), isEmpty);
      expect(trianglesOf(b: 8, c: 9, beta: 100), isEmpty);
      expect(trianglesOf(a: 1, b: 2, c: 3), isEmpty);
      expect(trianglesOf(a: 1, alpha: 90, beta: 90), isEmpty);
      expect(trianglesOf(a: 1, b: 1, gamma: 180), isEmpty);
    });

    test('stumpfer Winkel bei A: C liegt links von A', () {
      final [t] = trianglesOf(b: 2, c: 3, alpha: 120);
      _expectPoint(t.corners.$3, (-1, sqrt(3)));
      expect(t.widest, 1);
    });
  });

  test('symmetrische Punkte sind ein Dreieck', () {
    expect(Triangle.of((0, 0), (4, 3), (4, -3)), isNotNull);
    expect(Triangle.of((0, 0), (4, 3), (8, 6)), isNull);
    expect(Triangle.of((1, 1), (1, 1), (2, 5)), isNull);
  });

  group('Tool', () {
    Future<List<ToolOutput>> run(Map<String, Object?> values) async => [
      for (final section in (await runOk(
        'triangle_euclidic',
        values,
      ) as SectionsOutput).sections)
        section.output,
    ];

    test('3, 4, 5', () async {
      final sections = await run({});
      final values = {
        for (final row in (sections.first as TableOutput).rows)
          row[0].split('.').last: row[1],
      };
      expect(values['gamma'], '90');
      expect(values['kind_of_angles'], 'triangle_euclidic.kind_right');
      expect(values['perimeter'], '12');
      expect(values['area'], '6');
      expect(values['altitude_c'], '2.4');
      expect(values['median_c'], '2.5');
    });

    test('Punkte in mehreren Schreibweisen', () async {
      for (final [p, q, r] in [
        ['0 0', '4,5 0', '0 3,5'],
        ['0;0', '4.5; 0', '0 ; 3,5'],
        ['0,0', '4.5,0', '0, 3.5'],
      ]) {
        final sections = await run({
          'given': 'points',
          'point_a': p,
          'point_b': q,
          'point_c': r,
        });
        expect((sections[1] as TableOutput).rows.take(3), [
          ['A', '0', '0'],
          ['B', '4.5', '0'],
          ['C', '0', '3.5'],
        ]);
      }
    });

    test('Fehler', () async {
      Future<String> code(Map<String, Object?> values) async =>
          (await runErr('triangle_euclidic', values)).code;
      expect(await code({'side_c': ''}), 'error_triangle_values');
      expect(await code({'alpha': '10'}), 'error_triangle_values');
      expect(await code({'side_a': 'x'}), 'error_triangle_number');
      expect(await code({'side_a': '-3'}), 'error_triangle_number');
      expect(await code({'side_c': '9'}), 'error_triangle_impossible');
      expect(await code({'given': 'points'}), 'error_triangle_point');
      expect(
        await code({
          'given': 'points',
          'point_a': '0 0',
          'point_b': '1 1',
          'point_c': '2 2',
        }),
        'error_triangle_invalid',
      );
    });
  });
}
