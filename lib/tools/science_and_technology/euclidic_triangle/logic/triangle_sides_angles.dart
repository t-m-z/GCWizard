part of 'package:gc_wizard/tools/science_and_technology/euclidic_triangle/logic/triangle.dart';

/// Triangle from three sides or angles (in degrees), ordered as in [TRIANGLES_SW_TEXT].
/// A is the origin, B lies on the x-axis. Null, if there is no such triangle.
// https://www.arndt-bruenner.de/mathe/scripts/Dreiecksberechnung.htm
List<XYPoint>? triangleFromSidesAngles(int type, double value1, double value2, double value3) {
  double a, b, c;

  if (value1 <= 0 || value2 <= 0 || value3 <= 0) return null;

  switch (type) {
    case 0: // sss
      a = value1;
      b = value2;
      c = value3;
      break;
    case 1: // ssw: b, c, beta
      b = value1;
      c = value2;
      final beta = degToRadian(value3);
      final gamma = asin(c * sin(beta) / b);
      a = b * cos(gamma) + c * cos(beta);
      break;
    case 2: // sws: a, beta, c
      a = value1;
      c = value3;
      b = sqrt(a * a + c * c - 2 * a * c * cos(degToRadian(value2)));
      break;
    case 3: // wws: alpha, beta, c
      c = value3;
      a = c * sin(degToRadian(value1)) / sin(degToRadian(180 - value1 - value2));
      b = c * sin(degToRadian(value2)) / sin(degToRadian(180 - value1 - value2));
      break;
    case 4: // wsw: alpha, b, gamma
      b = value2;
      a = b * sin(degToRadian(value1)) / sin(degToRadian(180 - value1 - value3));
      c = b * sin(degToRadian(value3)) / sin(degToRadian(180 - value1 - value3));
      break;
    case 5: // sww: a, beta, gamma
      a = value1;
      b = a * sin(degToRadian(value2)) / sin(degToRadian(180 - value2 - value3));
      c = a * sin(degToRadian(value3)) / sin(degToRadian(180 - value2 - value3));
      break;
    default:
      return null;
  }

  // false for NaN, too
  if (!(a > 0 && b > 0 && c > 0 && a + b > c && b + c > a && c + a > b)) return null;

  final x = (b * b + c * c - a * a) / (2 * c);
  final points = [XYPoint(x: 0.0, y: 0.0), XYPoint(x: c, y: 0.0), XYPoint(x: x, y: sqrt(max(0.0, b * b - x * x)))];
  return triangleIsDegenerate(points[0], points[1], points[2]) ? null : points;
}
