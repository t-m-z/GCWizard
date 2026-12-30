/// Zeichnung eines Dreiecks mit Kreisen, Linien und Punkten.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/painter_scene.dart';
import 'triangle.dart';

// Farben wie in der alten App.
const _sides = 0xFF1565C0,
    _medians = 0xFFE65100,
    _altitudes = 0xFFFF9800,
    _circles = 0xFF2E7D32,
    _ninePoint = 0xFF8E24AA,
    _centers = 0xFFD32F2F,
    _paper = 0xFFFFFFFF;

/// Seitenlänge der Zeichnung.
const _size = 100.0;

/// Das Dreieck mit Um-, In- und Feuerbachkreis; [excircles] zeichnet statt der
/// Punkte X1 bis X22 die Ankreise.
PainterScene triangleScene(Triangle triangle, {bool excircles = false}) {
  final (p, q, r) = triangle.corners;
  final (exA, exB, exC) = triangle.excircles;
  final round = triangle.circumcircle, nine = triangle.ninePointCircle;
  final (footA, footB, footC) = triangle.altitudeFeet;
  final shown = [
    round,
    nine,
    if (!excircles)
      for (final foot in [footA, footB, footC]) (center: foot, radius: 0.0),
    if (excircles) ...[exA, exB, exC],
  ];
  var left = p.$1, right = p.$1, bottom = p.$2, top = p.$2;
  for (final (:center, :radius) in shown) {
    left = min(left, center.$1 - radius);
    right = max(right, center.$1 + radius);
    bottom = min(bottom, center.$2 - radius);
    top = max(top, center.$2 + radius);
  }
  const margin = 5.0;
  final scale = (_size - 2 * margin) / max(right - left, top - bottom);
  final width = (right - left) * scale + 2 * margin;
  final height = (top - bottom) * scale + 2 * margin;
  Point at(Point point) => (
    margin + (point.$1 - left) * scale,
    height - margin - (point.$2 - bottom) * scale,
  );

  PainterShape line(Point from, Point to, int color, [double stroke = 0.3]) =>
      PainterPolygon(strokeOutline(at(from), at(to), stroke), color: color);
  PainterShape ring(Circle circle, int color) {
    final (x, y) = at(circle.center);
    return PainterPolygon(
      ringOutline(x, y, circle.radius * scale, 0.3),
      color: color,
    );
  }

  Iterable<PainterShape> dot(Point point, int color, [String? name]) sync* {
    final (x, y) = at(point);
    if (x < 0 || y < 0 || x > width || y > height) return;
    yield PainterCircle(x, y, 0.6, color: color);
    if (name != null) {
      yield PainterText(x, y - 2, name, size: 2.6, color: color);
    }
  }

  Iterable<PainterShape> dots(Triple<Point> points, int color) => [
    for (final point in [points.$1, points.$2, points.$3]) ...dot(point, color),
  ];
  Iterable<PainterShape> fromCorners(Triple<Point> ends, int color) => [
    for (final (from, to) in [(p, ends.$1), (q, ends.$2), (r, ends.$3)])
      if (distanceOf(from, to) * scale > 1e-3) line(from, to, color),
  ];

  /// Ecken heißen außen, weg vom Schwerpunkt.
  PainterShape corner(Point point, String name) {
    final (x, y) = at(point);
    final (cx, cy) = at(triangle.centers[1]!);
    final far = max(sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy)), 1e-9);
    return PainterText(
      x + (x - cx) / far * 2.8,
      y + (y - cy) / far * 2.8,
      name,
      size: 4,
      color: _sides,
    );
  }

  return PainterScene(width, height, [
    PainterPolygon(rectOutline(0, 0, width, height), color: _paper),
    ring(round, _circles),
    ring(triangle.incircle, _circles),
    ring(nine, _ninePoint),
    if (excircles)
      for (final circle in [exA, exB, exC]) ring(circle, _circles)
    else ...[
      ...fromCorners(triangle.midpoints, _medians),
      ...fromCorners(triangle.altitudeFeet, _altitudes),
      ?_eulerLine(triangle, line),
    ],
    line(p, q, _sides, 0.6),
    line(q, r, _sides, 0.6),
    line(r, p, _sides, 0.6),
    ...dots(triangle.incircleTouches, _circles),
    if (excircles) ...[
      ...dots(triangle.excircleTouches, _circles),
      ...dots(triangle.ninePointTouches, _ninePoint),
      for (final (circle, name) in [(exA, 'a'), (exB, 'b'), (exC, 'c')])
        ...dot(circle.center, _circles, name),
    ] else ...[
      ...dots(triangle.midpoints, _medians),
      ...dots(triangle.altitudeFeet, _altitudes),
      for (final (i, center) in triangle.centers.indexed)
        if (center != null) ...dot(center, _centers, '${i + 1}'),
    ],
    corner(p, 'A'),
    corner(q, 'B'),
    corner(r, 'C'),
  ]);
}

/// Die Eulersche Gerade durch Umkreismittelpunkt und Schwerpunkt, so weit der
/// Umkreis reicht. Beim gleichseitigen Dreieck gibt es sie nicht.
PainterShape? _eulerLine(
  Triangle triangle,
  PainterShape Function(Point, Point, int, [double]) line,
) {
  final (:center, :radius) = triangle.circumcircle;
  final centroid = triangle.centers[1]!;
  final length = distanceOf(center, centroid);
  if (length < 1e-9 * radius) return null;
  final dx = (centroid.$1 - center.$1) / length * radius,
      dy = (centroid.$2 - center.$2) / length * radius;
  return line(
    (center.$1 - dx, center.$2 - dy),
    (center.$1 + dx, center.$2 + dy),
    _centers,
  );
}
