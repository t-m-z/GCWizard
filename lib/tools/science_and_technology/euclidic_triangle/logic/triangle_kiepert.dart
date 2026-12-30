part of 'package:gc_wizard/tools/science_and_technology/euclidic_triangle/logic/triangle.dart';

/// True, if the three points are on one line.
bool triangleIsDegenerate(XYPoint a, XYPoint b, XYPoint c) {
  final ab = _vectorAB(a, b);
  final ac = _vectorAB(a, c);
  final longest = max(max(_vectorLength(ab), _vectorLength(ac)), _vectorLength(_vectorAB(b, c)));
  return !((ab.x * ac.y - ab.y * ac.x).abs() > 1e-12 * longest * longest);
}

/// Points with the barycentric coordinates 1/(SA + t) : 1/(SB + t) : 1/(SC + t).
/// SA = (b² + c² - a²) / 2, t = [factor] * 2 * area.
///
/// The products instead of the reciprocals avoid a division by zero, e.g. for right triangles.
/// https://faculty.evansville.edu/ck6/encyclopedia/ETC.html
XYPoint _kiepertPoint(XYPoint a, XYPoint b, XYPoint c, double factor) {
  if (triangleIsDegenerate(a, b, c)) {
    return XYPoint(x: double.nan, y: double.nan);
  }
  final sides = triangleSidesXY(a, b, c);
  final sa = sides.a * sides.a;
  final sb = sides.b * sides.b;
  final sc = sides.c * sides.c;
  final t = factor * 2 * triangleAreaXY(a, b, c);
  final u = (sb + sc - sa) / 2 + t;
  final v = (sc + sa - sb) / 2 + t;
  final w = (sa + sb - sc) / 2 + t;
  return XYPoint.fromBarycentric(Triangle(a, b, c), v * w, w * u, u * v);
}
