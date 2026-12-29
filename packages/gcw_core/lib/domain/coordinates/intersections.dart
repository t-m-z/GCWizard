/// Schnittpunkte von Geodäten und Kreisen, Lotfußpunkt und Kreuzpeilung auf dem
/// Ellipsoid (ARC-027).
///
/// Geodäten schneiden und Lote fällen nach S. Baselga und J. C. Martínez-Llario
/// (2018) und C. F. F. Karney: Die Kugel liefert eine Näherung, die Geodäte den
/// Fehler, bis er verschwindet. Kreise schneiden durch Einschachteln.
library;

import 'dart:math';

import 'geodesy.dart';
import 'geographic_lib.dart';
import 'segments.dart';

/// Eine Geodäte durch [start] mit der Richtung [bearing] in Grad.
typedef Geodesic = ({Coordinate start, double bearing});

/// Ein Kreis auf dem Ellipsoid, [radius] in Metern.
typedef Circle = ({Coordinate center, double radius});

/// Genauigkeit in Metern: So weit dürfen sich Kreise verfehlen, die sich nur
/// berühren.
const _tolerance = 1e-6;

double _meanRadius(Ellipsoid ellipsoid) => (2 * ellipsoid.a + ellipsoid.b) / 3;

/// Winkel in (-180, 180].
double _signed(double angle) {
  final result = angle % 360.0;
  return result > 180 ? result - 360 : result;
}

/// Der nächste Schnittpunkt zweier Geodäten, die in beide Richtungen
/// weiterlaufen. `null`, wenn sie aufeinander liegen.
Coordinate? intersectGeodesics(Geodesic a, Geodesic b, Ellipsoid ellipsoid) {
  // Von fünf Stellen aus suchen, denn die Geodäten schneiden sich mehrfach.
  final quarter = _meanRadius(ellipsoid) * pi / 2;
  ({double a, double b})? best;
  for (final (x, y) in [
    (0.0, 0.0),
    (quarter, 0.0),
    (-quarter, 0.0),
    (0.0, quarter),
    (0.0, -quarter),
  ]) {
    final found = _intersectFrom(a, b, x, y, ellipsoid);
    if (found == null) return null;
    if (best == null ||
        found.a.abs() + found.b.abs() < best.a.abs() + best.b.abs()) {
      best = found;
    }
  }
  return projection(a.start, a.bearing, best!.a, ellipsoid);
}

/// Verschiebt die Punkte auf beiden Geodäten, bis sie zusammenfallen.
({double a, double b})? _intersectFrom(
  Geodesic lineA,
  Geodesic lineB,
  double a,
  double b,
  Ellipsoid ellipsoid,
) {
  final radius = _meanRadius(ellipsoid);
  for (var i = 0; i < 100; i++) {
    final pointA = geodeticDirect(lineA.start, lineA.bearing, a, ellipsoid);
    final pointB = geodeticDirect(lineB.start, lineB.bearing, b, ellipsoid);
    final between = geodeticInverse(
      Coordinate(pointA.lat2, normalizeLongitude(pointA.lon2)),
      Coordinate(pointB.lat2, normalizeLongitude(pointB.lon2)),
      ellipsoid,
    );
    final distance = between.s12;
    if (distance < 1e-9) {
      // An einem Pol zählen die Richtungen vom jeweiligen Längengrad aus.
      final turn =
          _signed(pointA.lon2 - pointB.lon2) * sin(degToRadian(pointA.lat2));
      final parallel = sin(degToRadian(pointA.azi2 - pointB.azi2 - turn)).abs();
      return parallel < 1e-12 ? null : (a: a, b: b);
    }
    // Kugeldreieck aus den beiden Punkten und dem gesuchten.
    final z = distance / radius;
    final angleA = degToRadian(_signed(between.azi1 - pointA.azi2));
    final angleB = degToRadian(_signed(between.azi2 - pointB.azi2));
    final sinA = sin(angleA), cosA = cos(angleA);
    final sinB = sin(angleB), cosB = cos(angleB);
    if (sinA.abs() < 1e-14 && sinB.abs() < 1e-14) return null;
    final flip = sin(angleB - angleA) < 0 ? -1 : 1;
    final stepA =
        radius *
        atan2(
          flip * sinB * sin(z),
          flip * (sinB * cosA * cos(z) - cosB * sinA),
        );
    final stepB =
        radius *
        atan2(
          flip * sinA * sin(z),
          flip * (-sinA * cosB * cos(z) + cosA * sinB),
        );
    a += stepA;
    b += stepB;
    if (stepA.abs() + stepB.abs() < 1e-8) break;
  }
  return (a: a, b: b);
}

/// Punkt auf der Geodäte, der [point] am nächsten liegt (Lotfußpunkt).
Coordinate orthogonalProjection(
  Coordinate point,
  Geodesic line,
  Ellipsoid ellipsoid,
) => _foot(point, line, ellipsoid).point;

({Coordinate point, double bearing}) _foot(
  Coordinate point,
  Geodesic line,
  Ellipsoid ellipsoid,
) {
  final radius = _meanRadius(ellipsoid);
  var along = 0.0;
  var foot = line.start, bearing = line.bearing;
  for (var i = 0; i < 100; i++) {
    final toPoint = geodeticInverse(foot, point, ellipsoid);
    if (toPoint.s12 < 1e-9) break;
    final z = toPoint.s12 / radius;
    final angle = degToRadian(toPoint.azi1 - bearing);
    final step = radius * atan2(sin(z) * cos(angle), cos(z));
    along += step;
    final moved = geodeticDirect(line.start, line.bearing, along, ellipsoid);
    foot = normalizeCoordinate(moved.lat2, moved.lon2);
    bearing = moved.azi2;
    if (step.abs() < 1e-8) break;
  }
  return (point: foot, bearing: bearing);
}

/// Schnittpunkte einer Geodäte, die in beide Richtungen weiterläuft, mit einem
/// Kreis: keiner, einer (Berührung) oder zwei, in Richtung der Geodäte.
List<Coordinate> intersectGeodesicAndCircle(
  Geodesic line,
  Circle circle,
  Ellipsoid ellipsoid,
) {
  final (point: foot, :bearing) = _foot(circle.center, line, ellipsoid);
  final height = distanceBearing(circle.center, foot, ellipsoid).distance;
  if ((height - circle.radius).abs() < _tolerance) return [foot];
  if (height > circle.radius) return const [];
  // Weiter als bis hierhin kann der Rand nicht liegen (Dreiecksungleichung).
  final limit = min(height + circle.radius + 1, pi * ellipsoid.b);
  return [
    for (final direction in [bearing + 180, bearing])
      ?_find(
        0,
        limit,
        (along) => projection(foot, direction, along, ellipsoid),
        (p) =>
            distanceBearing(circle.center, p, ellipsoid).distance -
            circle.radius,
      ),
  ];
}

/// Schnittpunkte zweier Kreise: keiner, einer (Berührung) oder zwei. `null`,
/// wenn beide Kreise gleich sind.
List<Coordinate>? intersectCircles(Circle a, Circle b, Ellipsoid ellipsoid) {
  // Über die halbe Erde hinaus sind Kreise nicht mehr eindeutig.
  if (max(a.radius, b.radius) > pi * ellipsoid.b) return const [];
  final between = distanceBearing(a.center, b.center, ellipsoid);
  Coordinate onA(double turn) =>
      projection(a.center, between.bearingAToB + turn, a.radius, ellipsoid);
  double error(Coordinate p) =>
      distanceBearing(b.center, p, ellipsoid).distance - b.radius;

  final near = onA(0), far = onA(180);
  final errorNear = error(near), errorFar = error(far);
  if (errorNear.abs() < _tolerance && errorFar.abs() < _tolerance) {
    return a.radius < _tolerance ? [a.center] : null;
  }
  if (errorNear.abs() < _tolerance) return [near];
  if (errorFar.abs() < _tolerance) return [far];
  // Rund um den Kreis wächst der Abstand zum anderen Mittelpunkt von der
  // zugewandten zur abgewandten Seite.
  if (errorNear > 0 || errorFar < 0) return const [];
  return [?_find(0, 180, onA, error), ?_find(0, -180, onA, error)];
}

/// Schachtelt die Nullstelle von [error] zwischen [from] und [to] ein. `null`,
/// wenn das Vorzeichen dort nicht wechselt.
Coordinate? _find(
  double from,
  double to,
  Coordinate Function(double) at,
  double Function(Coordinate) error,
) {
  if (error(at(from)) > 0 || error(at(to)) < 0) return null;
  for (var i = 0; i < 100; i++) {
    final middle = (from + to) / 2;
    if (middle == from || middle == to) break;
    final point = at(middle);
    final e = error(point);
    if (e.abs() < 1e-9) return point;
    if (e < 0) {
      from = middle;
    } else {
      to = middle;
    }
  }
  return at((from + to) / 2);
}

/// Punkt, von dem aus [a] in Richtung [bearingA] und [b] in Richtung [bearingB]
/// liegt. Gibt es mehrere, zählt der nächste; `null`, wenn keiner zu finden ist.
Future<Coordinate?> crossBearing(
  Coordinate a,
  double bearingA,
  Coordinate b,
  double bearingB,
  Ellipsoid ellipsoid, {
  Future<void> Function()? checkpoint,
}) async {
  Coordinate? best;
  var bestLength = double.infinity;
  final middle = segmentLine(a, b, 2, ellipsoid).points.single;
  final span = max(distanceBearing(a, b, ellipsoid).distance, 1.0);
  final starts = [
    // Ohne die Krümmung der Erde wäre es der Schnittpunkt der Gegenrichtungen.
    ?intersectGeodesics(
      (start: a, bearing: bearingA + 180),
      (start: b, bearing: bearingB + 180),
      ellipsoid,
    ),
    for (final distance in [span, 2e6, 6e6, 1.2e7])
      for (var bearing = 0.0; bearing < 360; bearing += 90)
        projection(middle, bearing, distance, ellipsoid),
  ];
  for (final (i, start) in starts.indexed) {
    // Trifft die erste Näherung, ist es der nächste Punkt.
    if (i == 1 && best != null) break;
    await checkpoint?.call();
    await checkpoint?.call();
    final found = _crossBearingFrom(start, a, bearingA, b, bearingB, ellipsoid);
    if (found == null) continue;
    final length =
        distanceBearing(found, a, ellipsoid).distance +
        distanceBearing(found, b, ellipsoid).distance;
    if (length < bestLength) {
      best = found;
      bestLength = length;
    }
  }
  return best;
}

Coordinate? _crossBearingFrom(
  Coordinate start,
  Coordinate a,
  double bearingA,
  Coordinate b,
  double bearingB,
  Ellipsoid ellipsoid,
) => solveOnEllipsoid(
  start,
  ellipsoid,
  errors: (p) => (
    _signed(distanceBearing(p, a, ellipsoid).bearingAToB - bearingA),
    _signed(distanceBearing(p, b, ellipsoid).bearingAToB - bearingB),
  ),
  reach: (p) => min(
    distanceBearing(p, a, ellipsoid).distance,
    distanceBearing(p, b, ellipsoid).distance,
  ),
  angles: true,
  goal: 1e-11,
  tolerance: 1e-7,
);

/// Sucht ab [start] den Punkt, an dem beide [errors] null sind: Newton-Verfahren
/// mit gedämpften Schritten nach Norden und Osten.
///
/// Mit [angles] sind die Fehler Winkel in Grad, sonst Längen in Metern.
/// [reach] ist die Größenordnung in Metern, in der sich die Fehler ändern;
/// [goal] beendet die Suche, bis [tolerance] gilt das Ergebnis.
Coordinate? solveOnEllipsoid(
  Coordinate start,
  Ellipsoid ellipsoid, {
  required (double, double) Function(Coordinate) errors,
  required double Function(Coordinate) reach,
  bool angles = false,
  required double goal,
  required double tolerance,
}) {
  double size((double, double) e) => max(e.$1.abs(), e.$2.abs());
  double change(double from, double to) =>
      angles ? _signed(to - from) : to - from;

  var point = start;
  var error = errors(point);
  var before = double.infinity;
  for (var i = 0; i < 60 && size(error) > goal; i++) {
    // Ohne Lösung in der Nähe wird es kaum noch besser: aufgeben.
    if (i % 6 == 5) {
      if (size(error) > before / 2) break;
      before = size(error);
    }
    final scale = reach(point);
    if (scale < 1e-6) return null;
    final h = max(scale * 1e-5, 1e-3);
    final north = errors(projection(point, 0, h, ellipsoid));
    final east = errors(projection(point, 90, h, ellipsoid));
    final a1 = change(error.$1, north.$1), a2 = change(error.$1, east.$1);
    final b1 = change(error.$2, north.$2), b2 = change(error.$2, east.$2);
    final determinant = a1 * b2 - a2 * b1;
    if (determinant == 0) return null;
    final stepNorth = -h * (error.$1 * b2 - error.$2 * a2) / determinant;
    final stepEast = -h * (a1 * error.$2 - b1 * error.$1) / determinant;
    final direction = radianToDeg(atan2(stepEast, stepNorth));
    var length = min(
      sqrt(stepNorth * stepNorth + stepEast * stepEast),
      max(scale, 1e5),
    );
    var moved = false;
    for (var half = 0; half < 40; half++, length /= 2) {
      final next = projection(point, direction, length, ellipsoid);
      final nextError = errors(next);
      if (size(nextError) < size(error)) {
        point = next;
        error = nextError;
        moved = true;
        break;
      }
    }
    if (!moved) break;
  }
  return size(error) < tolerance ? point : null;
}

/// Abstand von [point] zur Geodäte in Metern: positiv rechts von ihr, negativ
/// links.
double signedDistance(Coordinate point, Geodesic line, Ellipsoid ellipsoid) {
  final (point: foot, :bearing) = _foot(point, line, ellipsoid);
  final side = distanceBearing(foot, point, ellipsoid);
  final right = sin(degToRadian(side.bearingAToB - bearing)) >= 0;
  return right ? side.distance : -side.distance;
}
