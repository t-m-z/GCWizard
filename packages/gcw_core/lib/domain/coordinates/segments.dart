/// Strecken und Winkel in gleiche Teile teilen (ARC-027).
library;

import 'geodesy.dart';

/// Die [count] - 1 Punkte, die die Geodäte von [start] nach [end] in [count]
/// gleich lange Abschnitte teilen, und deren Länge in Metern.
({List<Coordinate> points, double length}) segmentLine(
  Coordinate start,
  Coordinate end,
  int count,
  Ellipsoid ellipsoid,
) {
  final line = distanceBearing(start, end, ellipsoid);
  final length = line.distance / count;
  return (
    points: [
      for (var i = 1; i < count; i++)
        projection(start, line.bearingAToB, i * length, ellipsoid),
    ],
    length: length,
  );
}

/// Teilt den Winkel von [bearing1] im Uhrzeigersinn bis [bearing2]. Bei
/// gleichen Peilungen ist er ein voller Kreis.
({List<double> bearings, double angle}) segmentAngle(
  double bearing1,
  double bearing2,
  int count,
) {
  final first = normalizeBearing(bearing1);
  var last = normalizeBearing(bearing2);
  if (first >= last) last += 360.0;
  final angle = (last - first) / count;
  return (
    bearings: [for (var i = 1; i < count; i++) first + i * angle],
    angle: angle,
  );
}
