/// Mittelpunkte und Schwerpunkte (ARC-027).
library;

import 'dart:math';

import 'geodesy.dart';
import 'segments.dart';

/// Mittelpunkt und Abstand zu den Punkten in Metern.
typedef CenterPoint = ({Coordinate center, double distance});

CenterPoint centerOfTwo(Coordinate a, Coordinate b, Ellipsoid ellipsoid) {
  final (:points, :length) = segmentLine(a, b, 2, ellipsoid);
  return (center: points.single, distance: length);
}

/// Punkt mit gleichem Abstand zu allen dreien. Gibt es auf beiden Seiten der
/// Erde einen, zählt der nähere.
Future<CenterPoint> centerOfThree(
  Coordinate a,
  Coordinate b,
  Coordinate c,
  Ellipsoid ellipsoid, {
  Future<void> Function()? checkpoint,
}) async {
  if (equalsCoordinate(a, b) || equalsCoordinate(b, c)) {
    return centerOfTwo(a, c, ellipsoid);
  }
  if (equalsCoordinate(a, c)) return centerOfTwo(a, b, ellipsoid);

  List<double> distances(Coordinate p) => [
    for (final point in [a, b, c])
      distanceBearing(p, point, ellipsoid).distance,
  ];
  double mean(List<double> values) => values.reduce((x, y) => x + y) / 3;
  final sides = [
    distanceBearing(a, b, ellipsoid).distance,
    distanceBearing(b, c, ellipsoid).distance,
    distanceBearing(c, a, ellipsoid).distance,
  ];
  final center = await minimizeOnEllipsoid(
    _sphericalCenter(a, b, c),
    ellipsoid,
    // Höchstens 100 km, gut für kleine Dreiecke.
    step: (sides.reduce(max) / 4).clamp(1.0, 100000.0),
    maxIterations: 5000,
    checkpoint: checkpoint,
    cost: (p) {
      final values = distances(p), middle = mean(values);
      return values.fold(0, (sum, d) => sum + (d - middle) * (d - middle));
    },
  );
  return (center: center, distance: mean(distances(center)));
}

/// Sucht ab [start] den Punkt mit den kleinsten Kosten: in acht Richtungen, mit
/// immer kleineren Schritten.
Future<Coordinate> minimizeOnEllipsoid(
  Coordinate start,
  Ellipsoid ellipsoid, {
  required double step,
  required int maxIterations,
  required double Function(Coordinate) cost,
  Future<void> Function()? checkpoint,
}) async {
  var best = start;
  var bestCost = cost(best);
  for (var i = 0; step > 1e-10 && i < maxIterations; i++) {
    await checkpoint?.call();
    var better = false;
    for (var bearing = 0.0; bearing < 360; bearing += 45) {
      // Wird es in einer Richtung besser, gleich noch einen Schritt weiter.
      for (var further = 0; further < 2; further++) {
        final point = projection(best, bearing, step, ellipsoid);
        final pointCost = cost(point);
        if (!(pointCost < bestCost)) break;
        best = point;
        bestCost = pointCost;
        better = true;
      }
    }
    if (!better) step /= 2;
  }
  return best;
}

typedef _Vector = (double, double, double);

/// Mittelpunkt des Umkreises auf der Kugel.
Coordinate _sphericalCenter(Coordinate a, Coordinate b, Coordinate c) {
  final va = _vector(a), vb = _vector(b), vc = _vector(c);
  // Senkrecht auf der Ebene durch die drei Punkte.
  var normal = _cross(_minus(vb, va), _minus(vc, va));
  if (_length(normal) < 1e-15) normal = _cross(va, const (0, 0, 1));
  if (_length(normal) < 1e-15) normal = _cross(va, const (0, 1, 0));
  final (x, y, z) = normal;
  final (sx, sy, sz) = _plus(_plus(va, vb), vc);
  return x * sx + y * sy + z * sz < 0
      ? _coordinate((-x, -y, -z))
      : _coordinate(normal);
}

/// Schwerpunkt: Mittel der Punkte im Raum, auf die Oberfläche gebracht. `null`,
/// wenn sie sich aufheben, zum Beispiel ein Punkt und seine Antipode.
Coordinate? centerOfGravity(List<Coordinate> points) {
  if (points.length == 1) return points.first;
  final sum = points.map(_vector).fold(const (0.0, 0.0, 0.0), _plus);
  return _length(sum) < 1e-12 * points.length ? null : _coordinate(sum);
}

/// Mittel der Breiten und der Längen, je für sich. Die Längen zählen von der
/// Seite des Schwerpunkts aus, damit 179° und -179° zusammen 180° ergeben.
Coordinate? arithmeticMean(List<Coordinate> points) {
  if (points.length == 1) return points.first;
  final middle = centerOfGravity(points)?.longitude;
  if (middle == null) return null;
  var latitude = 0.0, longitude = 0.0;
  for (final point in points) {
    latitude += point.latitude;
    final offset = point.longitude - middle;
    longitude +=
        point.longitude - (offset > 180 ? 360 : 0) + (offset < -180 ? 360 : 0);
  }
  return normalizeCoordinate(
    latitude / points.length,
    longitude / points.length,
  );
}

_Vector _vector(Coordinate c) => (
  cos(c.latitudeInRad) * cos(c.longitudeInRad),
  cos(c.latitudeInRad) * sin(c.longitudeInRad),
  sin(c.latitudeInRad),
);

Coordinate _coordinate(_Vector v) => Coordinate(
  radianToDeg(atan2(v.$3, sqrt(v.$1 * v.$1 + v.$2 * v.$2))),
  radianToDeg(atan2(v.$2, v.$1)),
);

double _length(_Vector v) => sqrt(v.$1 * v.$1 + v.$2 * v.$2 + v.$3 * v.$3);

_Vector _plus(_Vector a, _Vector b) => (a.$1 + b.$1, a.$2 + b.$2, a.$3 + b.$3);

_Vector _minus(_Vector a, _Vector b) => (a.$1 - b.$1, a.$2 - b.$2, a.$3 - b.$3);

_Vector _cross(_Vector a, _Vector b) => (
  a.$2 * b.$3 - a.$3 * b.$2,
  a.$3 * b.$1 - a.$1 * b.$3,
  a.$1 * b.$2 - a.$2 * b.$1,
);
