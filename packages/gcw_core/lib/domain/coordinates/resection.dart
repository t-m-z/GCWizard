/// Rückwärtseinschnitt: der eigene Standort aus zwei Winkeln zwischen drei
/// bekannten Punkten (ARC-027).
library;

import 'dart:math';

import 'geodesy.dart';
import 'intersections.dart';

/// Alle gefundenen Punkte, von denen aus zwischen [a] und [b] der Winkel
/// [angleAB] und zwischen [b] und [c] der Winkel [angleBC] liegt (Grad), die
/// nächsten an [b] zuerst. Beide Winkel zählen in dieselbe Drehrichtung.
///
/// Es sind meist mehrere, denn auf der anderen Seite der Erde sieht man die
/// drei Punkte unter denselben Winkeln.
Future<List<Coordinate>> resection(
  Coordinate a,
  double angleAB,
  Coordinate b,
  double angleBC,
  Coordinate c,
  Ellipsoid ellipsoid, {
  Future<void> Function()? checkpoint,
}) async {
  final toA = distanceBearing(b, a, ellipsoid);
  final toC = distanceBearing(b, c, ellipsoid);
  final span = max(toA.distance, toC.distance);
  final found = <Coordinate>[];
  for (final turn in const [1, -1]) {
    // Rechtsherum, dann linksherum gezählt.
    (double, double) errors(Coordinate p) {
      final bearingB = distanceBearing(p, b, ellipsoid).bearingAToB;
      return (
        _signed(
          turn * (bearingB - distanceBearing(p, a, ellipsoid).bearingAToB) -
              angleAB,
        ),
        _signed(
          turn * (distanceBearing(p, c, ellipsoid).bearingAToB - bearingB) -
              angleBC,
        ),
      );
    }

    final starts = [
      ?_flat(b, toA, turn * angleAB, toC, turn * angleBC, ellipsoid),
      for (final distance in {span / 3, span, 3 * span, 3e6, 8e6})
        for (var bearing = 15.0; bearing < 360; bearing += 45)
          projection(b, bearing, min(distance, 1.9e7), ellipsoid),
      // Rund um den Punkt gegenüber.
      for (final distance in {span / 3, span, 3 * span})
        for (var bearing = 15.0; bearing < 360; bearing += 45)
          projection(
            Coordinate(
              -b.latitude,
              b.longitude > 0 ? b.longitude - 180 : b.longitude + 180,
            ),
            bearing,
            min(distance, 1.9e7),
            ellipsoid,
          ),
    ];
    for (final start in starts) {
      await checkpoint?.call();
      final point = solveOnEllipsoid(
        start,
        ellipsoid,
        errors: errors,
        reach: (p) => [
          for (final target in [a, b, c])
            distanceBearing(p, target, ellipsoid).distance,
        ].reduce(min),
        angles: true,
        goal: 1e-11,
        tolerance: 1e-7,
      );
      if (point == null) continue;
      if (found.every(
        (p) => distanceBearing(p, point, ellipsoid).distance > 0.1,
      )) {
        found.add(point);
      }
    }
  }
  double fromB(Coordinate p) => distanceBearing(p, b, ellipsoid).distance;
  return found..sort((p, q) => fromB(p).compareTo(fromB(q)));
}

double _signed(double angle) {
  final result = angle % 360.0;
  return result > 180 ? result - 360 : result;
}

/// Die Lösung in der Ebene um [b] nach V. Pierlot und M. Van Droogenbroeck
/// (ToTal, 2014); eine gute Näherung für kurze Entfernungen. Winkel zählen
/// rechtsherum.
Coordinate? _flat(
  Coordinate b,
  DistanceBearing toA,
  double angleAB,
  DistanceBearing toC,
  double angleBC,
  Ellipsoid ellipsoid,
) {
  (double, double) point(DistanceBearing to) {
    final bearing = degToRadian(to.bearingAToB);
    return (to.distance * sin(bearing), to.distance * cos(bearing));
  }

  // Die Formeln zählen linksherum, daher das Vorzeichen.
  double cot(double angle) => 1 / tan(degToRadian(-angle));
  final (x1, y1) = point(toA);
  final (x3, y3) = point(toC);
  final t12 = cot(angleAB), t23 = cot(angleBC);
  final t31 = (1 - t12 * t23) / (t12 + t23);
  final x12 = x1 + t12 * y1, y12 = y1 - t12 * x1;
  final x23 = x3 - t23 * y3, y23 = y3 + t23 * x3;
  final x31 = x3 + x1 + t31 * (y3 - y1), y31 = y3 + y1 - t31 * (x3 - x1);
  final k = x1 * x3 + y1 * y3 + t31 * (x1 * y3 - x3 * y1);
  final d = (x12 - x23) * (y23 - y31) - (y12 - y23) * (x23 - x31);
  final x = k * (y12 - y23) / d, y = k * (x23 - x12) / d;
  final distance = sqrt(x * x + y * y);
  if (!distance.isFinite || distance > 1.9e7) return null;
  return projection(b, radianToDeg(atan2(x, y)), distance, ellipsoid);
}
