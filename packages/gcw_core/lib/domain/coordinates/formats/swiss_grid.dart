/// Schweizer Landeskoordinaten LV03 und LV95 (Bern), übernommen aus der alten
/// App.
library;

import 'dart:math';

import '../../../src/coords_types.dart';
import '../datum_shift.dart';
import 'values.dart';

final _bessel = ellipsoidByName('Bessel 1841')!;
final _shift = datums['lv95']!;

final _lat0 = degToRadian(46.952405555555556); // Bern
final _lon0 = degToRadian(7.439583333333333);
final _e = sqrt(_bessel.e2);
final _alpha = sqrt(1 + _bessel.e2 / (1 - _bessel.e2) * pow(cos(_lat0), 4));
final _b0 = asin(sin(_lat0) / _alpha);
final _k =
    log(tan(pi / 4 + _b0 / 2)) -
    _alpha * log(tan(pi / 4 + _lat0 / 2)) +
    _alpha * _e / 2 * log((1 + _e * sin(_lat0)) / (1 - _e * sin(_lat0)));
final _radius =
    _bessel.a * sqrt(1 - _bessel.e2) / (1 - _bessel.e2 * pow(sin(_lat0), 2));

String formatSwissGrid(Coordinate coordinate, CoordinateOptions options) =>
    _format(coordinate, 0, 0);

/// LV95: Dieselbe Projektion mit einer Ziffer davor.
String formatSwissGridPlus(Coordinate coordinate, CoordinateOptions options) =>
    _format(coordinate, 2000000, 1000000);

Coordinate? parseSwissGrid(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final values = parseNumbers(input, 'YX');
  return values == null ? null : _toCoordinate(values[0], values[1]);
}

Coordinate? parseSwissGridPlus(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final values = parseNumbers(input, 'YX');
  if (values == null) return null;
  final [y, x] = values;
  // Sieben Stellen unterscheiden LV95 von LV03.
  if (!values.any((value) => value.abs() >= 1e6 && value.abs() < 1e7)) {
    return null;
  }
  return _toCoordinate(y - 2000000, x - 1000000);
}

String _format(Coordinate coordinate, double easting, double northing) {
  final point = shiftDatum(coordinate, _shift, back: true);
  final lat = point.latitudeInRad;
  final s =
      _alpha * log(tan(pi / 4 + lat / 2)) -
      _alpha * _e / 2 * log((1 + _e * sin(lat)) / (1 - _e * sin(lat))) +
      _k;
  final b = 2 * (atan(exp(s)) - pi / 4);
  final l = _alpha * (point.longitudeInRad - _lon0);
  // Lage auf der Kugel, gedreht mit Bern auf dem Äquator.
  final l1 = atan2(sin(l), sin(_b0) * tan(b) + cos(_b0) * cos(l));
  final b1 = asin(cos(_b0) * sin(b) - sin(_b0) * cos(b) * cos(l));
  final y = _radius * l1 + 600000 + easting;
  final x =
      _radius / 2 * log((1 + sin(b1)) / (1 - sin(b1))) + 200000 + northing;
  return 'Y: $y\nX: $x';
}

Coordinate? _toCoordinate(double easting, double northing) {
  final l1 = (easting - 600000) / _radius;
  final b1 = 2 * (atan(exp((northing - 200000) / _radius)) - pi / 4);
  final b = asin(cos(_b0) * sin(b1) + sin(_b0) * cos(b1) * cos(l1));
  final l = atan2(sin(l1), cos(_b0) * cos(l1) - sin(_b0) * tan(b1));
  final base = (log(tan(pi / 4 + b / 2)) - _k) / _alpha;
  var lat = b;
  for (var i = 0; i < 50; i++) {
    final s = base + _e * log(tan(pi / 4 + asin(_e * sin(lat)) / 2));
    final next = 2 * atan(exp(s)) - pi / 2;
    final done = (next - lat).abs() < 1e-14;
    lat = next;
    if (done) break;
  }
  final longitude = normalizeLongitude(radianToDeg(_lon0 + l / _alpha));
  final latitude = radianToDeg(lat);
  if (validCoordinate(latitude, longitude) == null) return null;
  return shiftDatum(Coordinate(latitude, longitude), _shift, back: false);
}
