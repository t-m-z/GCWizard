part of 'package:gc_wizard/tools/science_and_technology/euclidic_triangle/logic/triangle.dart';

/// Inner Napoleonpoint
XYPoint triangleNapoleonInnerPointXY(XYPoint a, XYPoint b, XYPoint c) => _kiepertPoint(a, b, c, -sqrt(3));

/// Outer Napoleonpoint
XYPoint triangleNapoleonOuterPointXY(XYPoint a, XYPoint b, XYPoint c) => _kiepertPoint(a, b, c, sqrt(3));
