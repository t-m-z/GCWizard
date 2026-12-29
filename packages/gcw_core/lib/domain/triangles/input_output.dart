/// Eingabe, Fehler und Karte der Dreiecks-Tools.
library;

import '../../src/coords.dart';
import '../../src/map_scene.dart';
import '../../src/output.dart';
import '../../src/result.dart';
import '../coordinates/course.dart';
import '../coordinates/input.dart';
import 'triangle.dart';

/// Namen der Seiten in der Reihenfolge der Berührpunkte und Seitenmitten.
const triangleSides = ['AB', 'BC', 'CA'];

/// Meist liegen dann zwei Ecken einander auf der Erde gegenüber.
const noTriangleResult = AppException('error_triangle_no_result');

Result<EllipsoidTriangle> readTriangle(
  CoordinateValue a,
  CoordinateValue b,
  CoordinateValue c,
) {
  final read = readCoordinates([a, b, c]);
  if (read case Err(:final error)) return Err(error);
  final points = (read as Ok<List<Coordinate>>).value;
  final triangle = EllipsoidTriangle(
    points[0],
    points[1],
    points[2],
    Ellipsoid.wgs84,
  );
  return triangle.isValid
      ? Ok(triangle)
      : const Err(AppException('error_triangle_invalid'));
}

/// Karte mit Ecken und Seiten, dazu [results] und [lines].
({String labelKey, ToolOutput output}) triangleMap(
  EllipsoidTriangle triangle, {
  Iterable<MapPoint> results = const [],
  Iterable<MapLine> lines = const [],
}) {
  final EllipsoidTriangle(:a, :b, :c, :ellipsoid) = triangle;
  return (
    labelKey: 'result.map',
    output: MapOutput(
      MapScene(
        points: [
          MapPoint(a, 'triangle.a'),
          MapPoint(b, 'triangle.b'),
          MapPoint(c, 'triangle.c'),
          ...results,
        ],
        lines: [
          for (final (from, to) in [(a, b), (b, c), (c, a)])
            Course.geodetic.line(from, to, ellipsoid),
          ...lines,
        ],
      ),
    ),
  );
}
