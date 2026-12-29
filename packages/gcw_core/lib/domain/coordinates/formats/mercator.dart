/// Karten in Mercator-Projektion: Mercator in Metern, Slippy Map und Quadtree
/// (Kacheln von OpenStreetMap und Bing Maps).
library;

import 'dart:math';

import '../../../src/coords_types.dart';
import 'values.dart';

/// Nordwert vor Ostwert, wie in der alten App.
Coordinate? parseMercator(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final values = parseNumbers(input, 'YX');
  if (values == null) return null;
  final [y, x] = values;
  final a = options.ellipsoid.a;
  return validCoordinate(
    radianToDeg(2 * atan(exp(y / a)) - pi / 2),
    radianToDeg(x / a),
  );
}

String formatMercator(Coordinate coordinate, CoordinateOptions options) {
  final a = options.ellipsoid.a;
  final lat = degToRadian(mercatorLatitude(coordinate.latitude));
  return 'Y: ${a * log(tan(pi / 4 + lat / 2))}\n'
      'X: ${a * coordinate.longitudeInRad}';
}

const _slippyMap = 'coords_slippymap_';

/// Zoomstufen 0 bis 30.
final slippyMapSubtypes = [
  for (var zoom = 0; zoom <= 30; zoom++)
    CoordinateSubtype('$_slippyMap$zoom', 'coord.slippymap.$zoom'),
];

int _zoom(CoordinateOptions options) =>
    int.parse(options.subtype!.substring(_slippyMap.length));

final _zoomSuffix = RegExp(
  r'\s*,?\s*(?:zoom|z)\s*:?\s*(\d{1,2})\s*$',
  caseSensitive: false,
);

/// Eine Zoomstufe im Text gilt vor der gewählten.
Coordinate? parseSlippyMap(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final suffix = _zoomSuffix.firstMatch(input);
  final values = parseNumbers(input.substring(0, suffix?.start), 'XY');
  if (values == null) return null;
  final tiles = pow(
    2.0,
    suffix == null ? _zoom(options) : int.parse(suffix.group(1)!),
  );
  final [x, y] = values;
  if (x < 0 || y < 0 || x > tiles || y > tiles) return null;
  return _fromTile(x / tiles, y / tiles);
}

String formatSlippyMap(Coordinate coordinate, CoordinateOptions options) {
  final zoom = _zoom(options);
  final tiles = pow(2.0, zoom);
  final (x, y) = _toTile(coordinate);
  return 'X: ${x * tiles}\nY: ${y * tiles}\nZoom: $zoom';
}

/// Lage auf der Weltkarte, je 0 bis 1 von links oben.
(double, double) _toTile(Coordinate coordinate) {
  final lat = degToRadian(mercatorLatitude(coordinate.latitude));
  return (
    (coordinate.longitude + 180) / 360,
    (1 - log(tan(pi / 4 + lat / 2)) / pi) / 2,
  );
}

Coordinate? _fromTile(double x, double y) => validCoordinate(
  radianToDeg(2 * atan(exp(pi * (1 - 2 * y))) - pi / 2),
  x * 360 - 180,
);

const _quadtreeLength = 40;

/// Ziffern 0 bis 3, je Stufe ein Viertel der Kachel davor.
Coordinate? parseQuadtree(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final text = input.trim();
  if (!RegExp(r'^[0-3]+$').hasMatch(text)) return null;
  var x = 0.0, y = 0.0, size = 1.0;
  for (final digit in text.codeUnits.map((unit) => unit - 0x30)) {
    size /= 2;
    x += digit % 2 * size;
    y += digit ~/ 2 * size;
  }
  return _fromTile(x, y);
}

String formatQuadtree(Coordinate coordinate, CoordinateOptions options) {
  var (x, y) = _toTile(coordinate);
  // Der Kartenrand gehört zur letzten Kachel.
  x = x.clamp(0, 1 - 1e-15);
  y = y.clamp(0, 1 - 1e-15);
  final out = StringBuffer();
  for (var i = 0; i < _quadtreeLength; i++) {
    x *= 2;
    y *= 2;
    out.write(2 * y.floor() + x.floor());
    x -= x.floor();
    y -= y.floor();
  }
  return '$out';
}
