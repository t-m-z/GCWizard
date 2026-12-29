/// Niederländisches Gitter (Rijksdriehoek), nach
/// https://github.com/djvanderlaan/rijksdriehoek (MIT). Die Näherung gilt in
/// den Niederlanden.
library;

import 'dart:math';

import '../../../src/coords_types.dart';
import 'values.dart';

// Amersfoort
const _x0 = 155000.0;
const _y0 = 463000.0;
const _lat0 = 52.15517440;
const _lon0 = 5.38720621;

/// Glieder `(p, q, Faktor)` der Reihen.
typedef _Series = List<(int, int, double)>;

const _Series _toX = [
  (0, 1, 190094.945),
  (1, 1, -11832.228),
  (2, 1, -114.221),
  (0, 3, -32.391),
  (1, 0, -0.705),
  (3, 1, -2.340),
  (1, 3, -0.608),
  (0, 2, -0.008),
  (2, 3, 0.148),
];
const _Series _toY = [
  (1, 0, 309056.544),
  (0, 2, 3638.893),
  (2, 0, 73.077),
  (1, 2, -157.984),
  (3, 0, 59.788),
  (0, 1, 0.433),
  (2, 2, -6.439),
  (1, 1, -0.032),
  (0, 4, 0.092),
  (1, 4, -0.054),
];
const _Series _toLat = [
  (0, 1, 3235.65389),
  (2, 0, -32.58297),
  (0, 2, -0.24750),
  (2, 1, -0.84978),
  (0, 3, -0.06550),
  (2, 2, -0.01709),
  (1, 0, -0.00738),
  (4, 0, 0.00530),
  (2, 3, -0.00039),
  (4, 1, 0.00033),
  (1, 1, -0.00012),
];
const _Series _toLon = [
  (1, 0, 5260.52916),
  (1, 1, 105.94684),
  (1, 2, 2.45656),
  (3, 0, -0.81885),
  (1, 3, 0.05594),
  (3, 1, -0.05607),
  (0, 1, 0.01199),
  (3, 2, -0.00256),
  (1, 4, 0.00128),
];

double _sum(_Series series, double a, double b) {
  var sum = 0.0;
  for (final (p, q, factor) in series) {
    sum += factor * pow(a, p) * pow(b, q);
  }
  return sum;
}

Coordinate? parseDutchGrid(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final values = parseNumbers(input, 'XY');
  if (values == null) return null;
  final dx = (values[0] - _x0) / 1e5, dy = (values[1] - _y0) / 1e5;
  return validCoordinate(
    _lat0 + _sum(_toLat, dx, dy) / 3600,
    _lon0 + _sum(_toLon, dx, dy) / 3600,
  );
}

String formatDutchGrid(Coordinate coordinate, CoordinateOptions options) {
  final dLat = 0.36 * (coordinate.latitude - _lat0);
  final dLon = 0.36 * (coordinate.longitude - _lon0);
  return 'X: ${_x0 + _sum(_toX, dLat, dLon)}\n'
      'Y: ${_y0 + _sum(_toY, dLat, dLon)}';
}
