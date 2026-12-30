part of 'package:gc_wizard/tools/science_and_technology/euclidic_triangle/logic/triangle.dart';

XYPoint triangleClawsonPointXY(XYPoint a, XYPoint b, XYPoint c){
  Triangle t = Triangle(a, b, c);
  double sa = t.sides.a * t.sides.a;
  double sb = t.sides.b * t.sides.b;
  double sc = t.sides.c * t.sides.c;
  // products instead of reciprocals, because one of them is zero for right triangles
  double u = -sa + sb + sc;
  double v = sa - sb + sc;
  double w = sa + sb - sc;
  return XYPoint.fromBarycentric(t, t.sides.a * v * w, t.sides.b * w * u, t.sides.c * u * v);
}
