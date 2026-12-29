/// S2-Zellen von Google: Die Kugel wird auf einen Würfel projiziert, jede Seite
/// entlang einer Hilbert-Kurve durchgezählt. Der Code ist die Nummer der Zelle.
///
/// Gerechnet wird mit einzelnen Kurvenschritten statt mit 64-Bit-Zahlen, die es
/// im Browser nicht gibt. Quelle: https://github.com/google/s2geometry
/// (Apache-Lizenz 2.0).
library;

import 'dart:math';

import '../../../src/coords_types.dart';

const _levels = 30;
const _prefix = 'coords_s2cellshilbert_';

const s2CellsSubtypes = [
  CoordinateSubtype('${_prefix}quadratic', 'coord.s2cells.quadratic'),
  CoordinateSubtype('${_prefix}tan', 'coord.s2cells.tan'),
  CoordinateSubtype('${_prefix}linear', 'coord.s2cells.linear'),
];

/// Reihenfolge der vier Viertel (`2 * i + j`) je Ausrichtung der Kurve.
const _quarters = [
  [0, 1, 3, 2],
  [0, 2, 3, 1],
  [3, 2, 0, 1],
  [3, 1, 0, 2],
];

/// Änderung der Ausrichtung je Schritt.
const _turns = [1, 0, 0, 3];

/// Von der Würfelseite (−1 bis 1) auf gleichmäßigere Zellen (0 bis 1).
double _toCell(double u, String subtype) => switch (subtype) {
  '${_prefix}tan' => 2 / pi * atan(u) + 0.5,
  '${_prefix}linear' => (u + 1) / 2,
  _ => u >= 0 ? sqrt(1 + 3 * u) / 2 : 1 - sqrt(1 - 3 * u) / 2,
};

double _fromCell(double s, String subtype) => switch (subtype) {
  '${_prefix}tan' => tan(pi / 2 * s - pi / 4),
  '${_prefix}linear' => 2 * s - 1,
  _ => s >= 0.5 ? (4 * s * s - 1) / 3 : (1 - 4 * (1 - s) * (1 - s)) / 3,
};

String formatS2Cells(Coordinate coordinate, CoordinateOptions options) {
  final lat = coordinate.latitudeInRad, lon = coordinate.longitudeInRad;
  final x = cos(lat) * cos(lon), y = cos(lat) * sin(lon), z = sin(lat);
  final ax = x.abs(), ay = y.abs(), az = z.abs();
  final axis = ax > ay ? (ax > az ? 0 : 2) : (ay > az ? 1 : 2);
  final face = [x, y, z][axis] < 0 ? axis + 3 : axis;
  final (u, v) = switch (face) {
    0 => (y / x, z / x),
    1 => (-x / y, z / y),
    2 => (-x / z, -y / z),
    3 => (z / x, y / x),
    4 => (z / y, -x / y),
    _ => (-y / z, -x / z),
  };
  final subtype = options.subtype!;
  var s = _toCell(u, subtype).clamp(0, 1 - 1e-15).toDouble();
  var t = _toCell(v, subtype).clamp(0, 1 - 1e-15).toDouble();
  final bits = StringBuffer(face.toRadixString(2).padLeft(3, '0'));
  var orientation = face & 1;
  for (var level = 0; level < _levels; level++) {
    s *= 2;
    t *= 2;
    final position = _quarters[orientation].indexOf(2 * s.floor() + t.floor());
    s -= s.floor();
    t -= t.floor();
    bits.write(position.toRadixString(2).padLeft(2, '0'));
    orientation ^= _turns[position];
  }
  bits.write('1');
  final text = '$bits';
  return [
    for (var i = 0; i < 64; i += 4)
      int.parse(text.substring(i, i + 4), radix: 2).toRadixString(16),
  ].join();
}

/// Kürzere Codes sind größere Zellen; gelesen wird immer die Mitte.
Coordinate? parseS2Cells(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final token = input.trim().toLowerCase();
  if (!RegExp(r'^[0-9a-f]{1,16}$').hasMatch(token)) return null;
  final bits = [
    for (final digit in token.split(''))
      int.parse(digit, radix: 16).toRadixString(2).padLeft(4, '0'),
  ].join().padRight(64, '0');
  final face = int.parse(bits.substring(0, 3), radix: 2);
  // Hinter den Schritten steht eine 1, danach nur Nullen.
  final end = bits.lastIndexOf('1');
  if (face > 5 || end < 3 || end.isEven) return null;
  var s = 0.0, t = 0.0, size = 1.0;
  var orientation = face & 1;
  for (var i = 3; i < end; i += 2) {
    final position = int.parse(bits.substring(i, i + 2), radix: 2);
    final quarter = _quarters[orientation][position];
    size /= 2;
    s += quarter ~/ 2 * size;
    t += quarter % 2 * size;
    orientation ^= _turns[position];
  }
  final u = _fromCell(s + size / 2, options.subtype!);
  final v = _fromCell(t + size / 2, options.subtype!);
  final (x, y, z) = switch (face) {
    0 => (1.0, u, v),
    1 => (-u, 1.0, v),
    2 => (-u, -v, 1.0),
    3 => (-1.0, -v, -u),
    4 => (v, -1.0, -u),
    _ => (v, u, -1.0),
  };
  return Coordinate(
    radianToDeg(atan2(z, sqrt(x * x + y * y))),
    radianToDeg(atan2(y, x)),
  );
}
