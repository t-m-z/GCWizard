import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/euclidic_triangle/logic/triangle.dart';

void main() {
  group("triangle.triangleFromSidesAngles:", () {
    // a = 6, b = 9, c = 13 and a triangle with an obtuse angle in A
    for (var sides in [[6.0, 9.0, 13.0], [13.0, 6.0, 9.0], [3.0, 4.0, 5.0]]) {
      final [a, b, c] = sides;
      final given = triangleFromSidesAngles(0, a, b, c)!;
      final angles = Triangle(given[0], given[1], given[2]).angles;
      final inputs = [
        [a, b, c],
        [b, c, angles.beta],
        [a, angles.beta, c],
        [angles.alpha, angles.beta, c],
        [angles.alpha, b, angles.gamma],
        [a, angles.beta, angles.gamma],
      ];
      for (var type = 0; type < inputs.length; type++) {
        if (type == 1 && angles.gamma > 89.9) continue; // the other solution
        test('sides: $sides type: ${SIDE_ANGLE_TYPES[type]}', () {
          final points = triangleFromSidesAngles(type, inputs[type][0], inputs[type][1], inputs[type][2])!;
          final actual = Triangle(points[0], points[1], points[2]).sides;
          expect(actual.a, closeTo(a, 1e-9));
          expect(actual.b, closeTo(b, 1e-9));
          expect(actual.c, closeTo(c, 1e-9));
        });
      }
    }

    test('impossible', () {
      expect(triangleFromSidesAngles(0, 1, 2, 3), null);
      expect(triangleFromSidesAngles(0, 1, 2, 9), null);
      expect(triangleFromSidesAngles(0, -3, 4, 5), null);
      expect(triangleFromSidesAngles(1, 3, 8, 30), null);
      expect(triangleFromSidesAngles(3, 90, 90, 1), null);
    });
  });

  test("triangle.triangleIsDegenerate:", () {
    XYPoint p(double x, double y) => XYPoint(x: x, y: y);
    expect(triangleIsDegenerate(p(0, 0), p(4, 3), p(4, -3)), false);
    expect(triangleIsDegenerate(p(0, 0), p(4, 3), p(8, 6)), true);
    expect(triangleIsDegenerate(p(1, 1), p(1, 1), p(2, 5)), true);
  });
}
