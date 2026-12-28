/// Loxodromen: Linien mit gleichbleibender Richtung.
library;

import 'geodesy.dart';
import 'geographic_lib.dart';

DistanceBearing distanceBearingRhumb(
  Coordinate a,
  Coordinate b,
  Ellipsoid ellipsoid,
) {
  final data = rhumbInverse(a, b, ellipsoid);
  // Zwischen gleichen Punkten oder am selben Pol gibt es keine Richtung.
  final undefined =
      data.azi12.isNaN &&
      (data.s12 == 0.0 || (_isNearPole(a.latitude) && _isNearPole(b.latitude)));
  final bearing = undefined ? 0.0 : data.azi12;
  return DistanceBearing(
    distance: data.s12,
    bearingAToB: normalizeBearing(bearing),
    bearingBToA: normalizeBearing(bearing + 180.0),
  );
}

/// Zielpunkt ab [start]; `null`, wenn die Strecke über einen Pol hinausführt.
/// Dort endet jede Loxodrome.
Coordinate? projectionRhumb(
  Coordinate start,
  double bearing,
  double distance,
  Ellipsoid ellipsoid,
) {
  if (distance == 0.0) return start;
  final (:lat2, :lon2) = rhumbDirect(
    start,
    normalizeBearing(bearing),
    distance,
    ellipsoid,
  );
  if (!lon2.isNaN) return Coordinate(lat2, lon2);
  return _isNearPole(lat2) ? Coordinate(lat2, 0) : null;
}

bool _isNearPole(double latitude) => latitude.abs() > 90 - 1e-5;
