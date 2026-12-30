import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/euclidic_triangle/logic/triangle.dart';

void _expectPoint(XYPoint actual, double x, double y) {
  expect(actual.x, closeTo(x, 1e-9));
  expect(actual.y, closeTo(y, 1e-9));
}

XYPoint _intersection(XYPoint a, XYPoint b, XYPoint c, XYPoint d) =>
    intersectVectors(XYLine(P1: a, P2: b), XYLine(P1: c, P2: d))!;

/// Center of the equilateral triangle on the side p-q; [side] chooses one of both.
XYPoint _center(XYPoint p, XYPoint q, double side) {
  const height = 0.28867513459481287; // 1 / (2 * sqrt(3))
  final d = q - p;
  return XYPoint(x: (p.x + q.x) / 2 + side * height * d.y, y: (p.y + q.y) / 2 - side * height * d.x);
}

void main() {
  // counterclockwise: side 1 is outside
  final a = XYPoint(x: 1, y: 2), b = XYPoint(x: 8, y: 1), c = XYPoint(x: 3, y: 7);

  group("triangle.napoleon:", () {
    for (var move in [XYPoint(x: 0, y: 0), XYPoint(x: 100, y: -50)]) {
      final p = a + move, q = b + move, r = c + move;
      test('lines from the corners to the centers, moved by ${move.x} ${move.y}', () {
        final outer = _intersection(p, _center(q, r, 1), q, _center(r, p, 1));
        final inner = _intersection(p, _center(q, r, -1), q, _center(r, p, -1));
        _expectPoint(triangleNapoleonOuterPointXY(p, q, r), outer.x, outer.y);
        _expectPoint(triangleNapoleonInnerPointXY(p, q, r), inner.x, inner.y);
      });
    }
  });

  // values from the definitions of the points, see the tests of the rebuild
  group("triangle.other centers:", () {
    final t = Triangle(a, b, c);
    test('general triangle', () {
      _expectPoint(t.X13, 3.195564453824621, 3.4333728746253325);
      _expectPoint(t.X14, 2.45512911490173, 6.870536330923217);
      _expectPoint(t.X17, 3.5760728039019583, 3.4233495038251185);
      _expectPoint(t.X18, 5.142237055252972, 2.8329885243438953);
      _expectPoint(t.X22, 6.502839705009747, 3.5236076968720855);
    });
    test('right triangle', () {
      final right = Triangle(XYPoint(x: 0, y: 0), XYPoint(x: 4, y: 0), XYPoint(x: 0, y: 3));
      _expectPoint(right.X4, 0, 0);
      _expectPoint(right.X5, 1, 0.75);
      _expectPoint(right.X19, 0, 0);
    });
  });
}
