/// Koordinate und Winkel: Datentyp und Rechenhilfen für alle Koordinaten-Tools.
///
/// Eigener Typ statt `latlong2`: Der Kern braucht nur zwei Zahlen und ihre
/// Umrechnung ins Bogenmaß, dafür lohnt keine Abhängigkeit (AI-007).
library;

import 'dart:math';

/// Ein Punkt in Dezimalgrad (Breite, Länge).
final class Coordinate {
  final double latitude;
  final double longitude;
  const Coordinate(this.latitude, this.longitude);

  double get latitudeInRad => degToRadian(latitude);
  double get longitudeInRad => degToRadian(longitude);

  @override
  bool operator ==(Object other) =>
      other is Coordinate &&
      latitude == other.latitude &&
      longitude == other.longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'Coordinate($latitude, $longitude)';
}

double degToRadian(double deg) => deg * (pi / 180.0);
double radianToDeg(double rad) => rad * (180.0 / pi);

/// Peilung in `[0, 360)`.
double normalizeBearing(double bearing) => bearing % 360.0;

/// Länge in `(-180, 180]`.
double normalizeLongitude(double longitude) {
  final lon = longitude % 360.0;
  return lon > 180 ? lon - 360 : lon;
}

/// Bringt beide Werte in den gültigen Bereich. Eine Breite über 90° liegt auf
/// der anderen Seite des Pols, dabei springt die Länge um 180°:
/// `(92, 10)` ist `(88, -170)`. Deshalb gibt es keine Hilfe für die Breite allein.
Coordinate normalizeCoordinate(double latitude, double longitude) {
  if (!latitude.isFinite || !longitude.isFinite) {
    return const Coordinate(double.nan, double.nan);
  }
  var lat = latitude % 360.0; // [0, 360)
  if (lat > 270.0) lat -= 360.0;
  if (latitude >= -90 && latitude <= 90) lat = latitude; // ohne Rundung
  if (lat > 90.0) {
    lat = 180.0 - lat;
    longitude += 180.0;
  }
  return Coordinate(lat, normalizeLongitude(longitude));
}

bool doubleEquals(double a, double b, {double tolerance = 1e-10}) =>
    (a - b).abs() <= tolerance;

/// Gleicher Ort? An den Polen zählt nur die Breite, bei ±180° nicht das
/// Vorzeichen der Länge.
bool equalsCoordinate(Coordinate a, Coordinate b, {double tolerance = 1e-10}) {
  final first = normalizeCoordinate(a.latitude, a.longitude);
  final second = normalizeCoordinate(b.latitude, b.longitude);
  if (first.latitude.isNaN || second.latitude.isNaN) {
    return first.latitude.isNaN && second.latitude.isNaN;
  }
  bool close(double x, double y) => doubleEquals(x, y, tolerance: tolerance);

  if (!close(first.latitude, second.latitude)) return false;
  if (close(first.latitude.abs(), 90.0) && close(second.latitude.abs(), 90.0)) {
    return true;
  }
  return close(first.longitude, second.longitude) ||
      (close(first.longitude.abs(), 180.0) &&
          close(second.longitude.abs(), 180.0));
}

/// Gleiche Peilung? 359,99…° und 0° gelten als gleich.
bool equalsBearing(double a, double b, {double tolerance = 1e-10}) {
  final difference = (normalizeBearing(a) - normalizeBearing(b)).abs();
  return difference <= tolerance || 360.0 - difference <= tolerance;
}
