/// GeoHex V3: Sechsecke auf der Mercator-Karte.
///
/// Nach https://github.com/chsh/geohex4j und http://www.geohex.org/ von @sa2da
/// (beide MIT-Lizenz), übernommen aus der alten App.
library;

import 'dart:math';

import '../../../src/coords_types.dart';
import 'values.dart';

const _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
const _base = 20037508.34;
const _level = 20;

/// Steigung der schrägen Achse (30°).
final _slope = tan(pi / 6);

double _hexSize(int level) => _base / pow(3.0, level + 3);

int _power(int exponent) => pow(3, exponent).toInt();

final _pattern = RegExp(r'^[A-Za-z]{2}[0-8]{0,28}$');

Coordinate? parseGeohex(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final code = input.trim();
  if (!_pattern.hasMatch(code)) return null;
  final level = code.length - 2;
  final first = _letters.indexOf(code[0]) * 30 + _letters.indexOf(code[1]);
  var digits = '$first${code.substring(2)}';
  if (RegExp('^[15][^125][^125]').hasMatch(digits)) {
    digits = '${digits[0] == '5' ? '7' : '3'}${digits.substring(1)}';
  }
  digits = digits.padLeft(level + 3, '0');
  if (digits.length != level + 3 || digits.contains('9')) return null;
  var x = 0, y = 0;
  for (final (i, digit) in digits.split('').indexed) {
    final value = int.parse(digit), step = _power(level + 2 - i);
    x += (value ~/ 3 - 1) * step;
    y += (value % 3 - 1) * step;
  }
  final (column, row) = _wrap(x, y, level);
  final (latitude, longitude) = _center(column, row, level);
  return validCoordinate(latitude, longitude);
}

String formatGeohex(Coordinate coordinate, CoordinateOptions options) {
  final size = _hexSize(_level);
  final lat = degToRadian(mercatorLatitude(coordinate.latitude));
  final lon = coordinate.longitude * _base / 180;
  final north = log(tan(pi / 4 + lat / 2)) / pi * _base;
  final posX = (lon + north / _slope) / (6 * size);
  final posY = (north - _slope * lon) / (6 * size * _slope);
  final floorX = posX.floor(), floorY = posY.floor();
  final restX = posX - floorX, restY = posY - floorY;
  var x = posX.round(), y = posY.round();
  if (restY > 1 - restX) {
    if (restY < 2 * restX && restY > 0.5 * restX) {
      (x, y) = (floorX + 1, floorY + 1);
    }
  } else if (restY < 1 - restX) {
    if (restY > 2 * restX - 1 && restY < 0.5 * restX + 0.5) {
      (x, y) = (floorX, floorY);
    }
  }
  (x, y) = _wrap(x, y, _level);
  return _code(x, y, _level);
}

/// Mitte des Sechsecks in Grad.
(double, double) _center(int x, int y, int level) {
  final size = _hexSize(level);
  final north = (_slope * x * 6 * size + y * 6 * size * _slope) / 2;
  final east = (north - y * 6 * size * _slope) / _slope;
  final edge = (x - y).abs() == _power(level + 2);
  return (
    radianToDeg(2 * atan(exp(north / _base * pi)) - pi / 2),
    edge ? -180 : east / _base * 180,
  );
}

String _code(int x, int y, int level) {
  final (_, longitude) = _center(x, y, level);
  if ((x - y).abs() == _power(level + 2) && x > y) (x, y) = (y, x);
  final xs = <int>[], ys = <int>[];
  int digit(int rest, int half) => rest >= half ? 2 : (rest <= -half ? 0 : 1);
  for (var i = 0; i <= level + 2; i++) {
    final step = _power(level + 2 - i), half = (step + 1) ~/ 2;
    xs.add(digit(x, half));
    ys.add(digit(y, half));
    x -= (xs.last - 1) * step;
    y -= (ys.last - 1) * step;
  }
  if ((longitude == -180 || longitude >= 0) &&
      xs[1] == ys[1] &&
      xs[2] == ys[2]) {
    if (xs[0] == ys[0] + 1) {
      // 2 und 1 oder 1 und 0: vertauscht
      final first = xs[0];
      xs[0] = ys[0];
      ys[0] = first;
    }
  }
  final digits = [for (var i = 0; i < xs.length; i++) xs[i] * 3 + ys[i]];
  final first = digits[0] * 100 + digits[1] * 10 + digits[2];
  return _letters[first ~/ 30] + _letters[first % 30] + digits.skip(3).join();
}

/// Sechsecke jenseits von 180° gehören auf die andere Seite der Karte.
(int, int) _wrap(int x, int y, int level) {
  final limit = _power(level + 2), steps = (x - y).abs();
  if (steps == limit && x > y) return (y, x);
  if (steps <= limit) return (x, y);
  final diff = steps - limit;
  final diffX = diff ~/ 2, diffY = diff - diffX;
  return x > y
      ? (y + diffY + diffX, x - diffX - diffY)
      : (y - diffY - diffX, x + diffX + diffY);
}
