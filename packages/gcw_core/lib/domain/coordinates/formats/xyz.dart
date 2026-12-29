/// Geozentrische Koordinaten X, Y, Z in Metern (Höhe 0).
library;

import 'dart:math';

import '../../../src/coords_types.dart';
import '../fixed_number.dart';
import 'values.dart';

Coordinate? parseXyz(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final values = parseNumbers(input, 'XYZ');
  if (values == null) return null;
  final [x, y, z] = values;
  // Tief im Erdinneren liegt keine Koordinate, das sind andere Zahlen.
  if (sqrt(x * x + y * y + z * z) < 6e6) return null;
  final Ellipsoid(:a, :b, :e2) = options.ellipsoid;
  final p = sqrt(x * x + y * y);
  final beta = atan2(z * a, p * b);
  final latitude = atan2(
    z + e2 * a * a / b * pow(sin(beta), 3),
    p - e2 * a * pow(cos(beta), 3),
  );
  return validCoordinate(radianToDeg(latitude), radianToDeg(atan2(y, x)));
}

String formatXyz(Coordinate coordinate, CoordinateOptions options) {
  final Ellipsoid(:a, :e2) = options.ellipsoid;
  final lat = coordinate.latitudeInRad, lon = coordinate.longitudeInRad;
  final n = a / sqrt(1 - e2 * sin(lat) * sin(lat));
  String text(double value) => formatFixed(value, integers: 1, min: 1, max: 6);
  return 'X: ${text(n * cos(lat) * cos(lon))}\n'
      'Y: ${text(n * cos(lat) * sin(lon))}\n'
      'Z: ${text(n * (1 - e2) * sin(lat))}';
}
