/// Geodätische Grundaufgaben für Koordinaten-Tools: Entfernung und Richtung,
/// Wegpunktprojektion und ihre Umkehrung.
library;

import '../../src/coordinate.dart';
import 'distance_bearing.dart';
import '../../src/ellipsoid.dart';
import 'geographic_lib.dart';
import 'intervals.dart';
import 'vincenty.dart';

export '../../src/coordinate.dart';
export 'distance_bearing.dart';
export '../../src/ellipsoid.dart';

DistanceBearing distanceBearing(
  Coordinate a,
  Coordinate b,
  Ellipsoid ellipsoid,
) {
  final data = geodeticInverse(a, b, ellipsoid);
  return DistanceBearing(
    distance: data.s12,
    bearingAToB: normalizeBearing(data.azi1),
    bearingBToA: normalizeBearing(data.azi2 + 180.0),
  );
}

/// Zielpunkt ab [start] mit Peilung (Grad) und Entfernung (Meter).
Coordinate projection(
  Coordinate start,
  double bearing,
  double distance,
  Ellipsoid ellipsoid,
) {
  if (distance == 0.0) return start;
  final projected = geodeticDirect(
    start,
    normalizeBearing(bearing),
    distance,
    ellipsoid,
  );
  return normalizeCoordinate(projected.lat2, projected.lon2);
}

/// Wie [projection], schneller und etwas ungenauer: für Linien auf der Karte.
Coordinate projectionVincenty(
  Coordinate start,
  double bearing,
  double distance,
  Ellipsoid ellipsoid,
) {
  if (distance == 0.0) return start;
  final direct = vincentyDirect(
    start,
    normalizeBearing(bearing),
    distance,
    ellipsoid,
  );
  return normalizeCoordinate(direct.latitude, direct.longitude);
}

/// Startpunkt, von dem aus Peilung und Entfernung nach [target] führen.
/// `null` heißt: kein Punkt gefunden.
///
/// Zuerst das schnelle Verfahren nach Karney. Trifft es nicht, sucht die
/// Intervallrechnung weiter; sie dauert, daher [checkpoint] für Abbruch und
/// Zeitgrenze.
Future<Coordinate?> reverseProjection(
  Coordinate target,
  double bearing,
  double distance,
  Ellipsoid ellipsoid, {
  Future<void> Function()? checkpoint,
}) async {
  final azimuth = normalizeBearing(bearing);
  if (distance == 0.0) return target;
  if (azimuth == 0 || azimuth == 180) {
    return projection(target, azimuth - 180, distance, ellipsoid);
  }

  final candidate = reverseAzimuthalProjection(
    target,
    azimuth,
    distance,
    ellipsoid,
  );
  if (!candidate.latitude.isNaN &&
      !candidate.longitude.isNaN &&
      equalsCoordinate(
        target,
        projection(candidate, azimuth, distance, ellipsoid),
      )) {
    return candidate;
  }

  final found = await _ReverseProjectionCalculator(
    ellipsoid,
    target,
    azimuth,
    distance,
  ).check(checkpoint);
  for (final point in found) {
    final hit = projection(point, azimuth, distance, ellipsoid);
    if (equalsCoordinate(target, hit, tolerance: 1e-8)) return point;
  }
  return null;
}

class _ReverseProjectionCalculator extends IntervalCalculator {
  _ReverseProjectionCalculator(
    super.ells,
    this.target,
    this.bearing,
    this.distance,
  ) : super(eps: 1e-10);

  final Coordinate target;
  final double bearing;
  final double distance;

  @override
  bool checkCell(CoordinateCell cell) {
    final distances = cell.distanceTo(target);
    if (distance < distances.a || distance > distances.b) return false;
    final bearings = cell.bearingTo(target);
    return (bearings.a <= bearing && bearing <= bearings.b) ||
        (bearings.a <= bearing + 360.0 && bearing + 360.0 <= bearings.b);
  }
}
