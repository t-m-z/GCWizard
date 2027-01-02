/// Codes, die eine Koordinate als kurzen Text schreiben: Geohash, Geo3x3, GARS,
/// Bosch, Maidenhead, Makaney, Natural Area Code und Open Location Code.
///
/// Alle teilen ein Feld immer weiter in kleinere Felder. Gelesen wird je nach
/// Code die Ecke im Südwesten oder die Mitte des Feldes, wie in der alten App.
library;

import 'dart:math';

import '../../../src/coords_types.dart';
import 'values.dart';

/// Größter Wert unter 1; der Rand der Welt gehört zum letzten Feld.
const _belowOne = 1 - 1e-15;

/// Lage auf der Welt, je 0 bis unter 1 von Südwesten.
(double, double) _position(Coordinate c) => (
  ((c.longitude + 180) / 360).clamp(0, _belowOne).toDouble(),
  ((c.latitude + 90) / 180).clamp(0, _belowOne).toDouble(),
);

Coordinate? _coordinate(double x, double y) =>
    validCoordinate(y * 180 - 90, x * 360 - 180);

// Geohash

const _geohashAlphabet = '0123456789bcdefghjkmnpqrstuvwxyz';

Coordinate? parseGeohash(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final text = input.trim().toLowerCase();
  if (text.isEmpty) return null;
  var x = 0.0, y = 0.0, width = 1.0, height = 1.0;
  var isX = true;
  for (final character in text.split('')) {
    final value = _geohashAlphabet.indexOf(character);
    if (value < 0) return null;
    for (var bit = 16; bit > 0; bit ~/= 2) {
      final one = value & bit != 0;
      if (isX) {
        width /= 2;
        if (one) x += width;
      } else {
        height /= 2;
        if (one) y += height;
      }
      isX = !isX;
    }
  }
  return _coordinate(x + width / 2, y + height / 2);
}

String formatGeohash(Coordinate coordinate, CoordinateOptions options) {
  var (x, y) = _position(coordinate);
  final out = StringBuffer();
  for (var i = 0; i < 14; i++) {
    var value = 0;
    for (var bit = 0; bit < 5; bit++) {
      if ((i * 5 + bit).isEven) {
        x *= 2;
        value = value * 2 + x.floor();
        x -= x.floor();
      } else {
        y *= 2;
        value = value * 2 + y.floor();
        y -= y.floor();
      }
    }
    out.write(_geohashAlphabet[value]);
  }
  return '$out';
}

// Geo3x3 (https://geo3x3.com)

Coordinate? parseGeo3x3(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final text = input.trim().toUpperCase();
  if (!RegExp(r'^[EW+-][1-9]+$').hasMatch(text)) return null;
  var longitude = 'W-'.contains(text[0]) ? -180.0 : 0.0;
  var latitude = -90.0;
  var unit = 180.0;
  for (final digit in text.substring(1).codeUnits.map((c) => c - 0x31)) {
    unit /= 3;
    longitude += digit % 3 * unit;
    latitude += digit ~/ 3 * unit;
  }
  return validCoordinate(latitude + unit / 2, longitude + unit / 2);
}

String formatGeo3x3(Coordinate coordinate, CoordinateOptions options) {
  final east = coordinate.longitude >= 0;
  var x = (east ? coordinate.longitude : coordinate.longitude + 180) / 180;
  var y = (coordinate.latitude + 90) / 180;
  x = min(x, _belowOne);
  y = min(y, _belowOne);
  final out = StringBuffer(east ? 'E' : 'W');
  for (var i = 1; i < 20; i++) {
    x *= 3;
    y *= 3;
    out.write(x.floor() + y.floor() * 3 + 1);
    x -= x.floor();
    y -= y.floor();
  }
  return '$out';
}

// GARS (Global Area Reference System)

const _garsLetters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';

final _gars = RegExp(r'^(\d{3})([A-HJ-NP-Z]{2})([1-4])([1-9])$');

Coordinate? parseGars(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final match = _gars.firstMatch(input.trim().toUpperCase());
  if (match == null) return null;
  final column = int.parse(match.group(1)!) - 1;
  final letters = match.group(2)!;
  final row =
      _garsLetters.indexOf(letters[0]) * 24 + _garsLetters.indexOf(letters[1]);
  if (column < 0 || column >= 720 || row >= 360) return null;
  // Viertel und Tastenfeld zählen von Nordwesten.
  final quarter = int.parse(match.group(3)!) - 1;
  final key = int.parse(match.group(4)!) - 1;
  return validCoordinate(
    row / 2 + (1 - quarter ~/ 2) / 4 + (2 - key ~/ 3) / 12 - 90,
    column / 2 + quarter % 2 / 4 + key % 3 / 12 - 180,
  );
}

String formatGars(Coordinate coordinate, CoordinateOptions options) {
  // Felder von 5 Minuten, von Südwesten gezählt.
  final x = min(((coordinate.longitude + 180) * 12 + 1e-9).floor(), 4319);
  final y = min(((coordinate.latitude + 90) * 12 + 1e-9).floor(), 2159);
  final row = y ~/ 6;
  final quarter = (1 - y % 6 ~/ 3) * 2 + x % 6 ~/ 3 + 1;
  final key = (2 - y % 3) * 3 + x % 3 + 1;
  return '${x ~/ 6 + 1}'.padLeft(3, '0') +
      _garsLetters[row ~/ 24] +
      _garsLetters[row % 24] +
      '$quarter$key';
}

// Bosch (Patent DE10239432A1)

const _boschAlphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

Coordinate? parseBosch(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final text = input.trim().toUpperCase();
  if (!RegExp(r'^[A-Z0-9]+$').hasMatch(text)) return null;
  final first = _boschAlphabet.indexOf(text[0]);
  var x = first % 9 / 9, y = first ~/ 9 / 4;
  var width = 1 / 9, height = 1 / 4;
  for (final character in text.substring(1).split('')) {
    final value = _boschAlphabet.indexOf(character);
    width /= 6;
    height /= 6;
    x += value % 6 * width;
    y += value ~/ 6 * height;
  }
  return _coordinate(x, y);
}

String formatBosch(Coordinate coordinate, CoordinateOptions options) {
  var (x, y) = _position(coordinate);
  x *= 9;
  y *= 4;
  final out = StringBuffer(_boschAlphabet[y.floor() * 9 + x.floor()]);
  for (var i = 0; i < 15; i++) {
    x = (x - x.floor()) * 6;
    y = (y - y.floor()) * 6;
    out.write(_boschAlphabet[y.floor() * 6 + x.floor()]);
  }
  return '$out';
}

// Maidenhead Locator

final _maidenhead = RegExp(
  r'^[A-R]{2}(?:\d{2}(?:[A-X]{2}\d{2})*(?:[A-X]{2})?)?$',
);

Coordinate? parseMaidenhead(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final text = input.trim().toUpperCase();
  if (!_maidenhead.hasMatch(text)) return null;
  var x = 0.0, y = 0.0, size = 1.0;
  for (var i = 0; i < text.length; i += 2) {
    final digits = i % 4 == 2;
    size /= i == 0 ? 18 : (digits ? 10 : 24);
    final zero = digits ? 0x30 : 0x41;
    x += (text.codeUnitAt(i) - zero) * size;
    y += (text.codeUnitAt(i + 1) - zero) * size;
  }
  return _coordinate(x, y);
}

String formatMaidenhead(Coordinate coordinate, CoordinateOptions options) {
  final (x, y) = _position(coordinate);
  // Acht Paare: Buchstaben (18, dann 24) und Ziffern im Wechsel.
  const fields = 18 * 24 * 24 * 24 * 10 * 10 * 10 * 10;
  // Der Zuschlag gleicht Rundungsfehler aus und darf nicht über den Rand führen.
  int step(double value) => min((value * fields + 1e-5).floor(), fields - 1);
  var column = step(x), row = step(y);
  var out = '';
  for (var pair = 7; pair >= 0; pair--) {
    final base = pair.isOdd ? 10 : (pair == 0 ? 18 : 24);
    final zero = pair.isOdd ? 0x30 : 0x41;
    out = String.fromCharCodes([zero + column % base, zero + row % base]) + out;
    column ~/= base;
    row ~/= base;
  }
  return out;
}

// Makaney Code (Ziyad S. Al-Salloum, http://www.makaney.net)

const _makaneyDigits = 'abo2zptscjkwmgnxqfd984ery3h5l76ui';

final _makaney = RegExp(
  '^(-?)([$_makaneyDigits]{1,4})([+-])([$_makaneyDigits]{1,5})\$',
);

Coordinate? parseMakaney(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final match = _makaney.firstMatch(input.trim().toLowerCase());
  if (match == null) return null;
  double value(int group, String sign) {
    var number = 0;
    for (final digit in match.group(group)!.split('')) {
      number = number * 33 + _makaneyDigits.indexOf(digit);
    }
    return (sign == '-' ? -number : number) / 10000;
  }

  return validCoordinate(value(2, match.group(1)!), value(4, match.group(3)!));
}

/// Der Standard rundet auf vier Stellen; die alte App schnitt ab.
String formatMakaney(Coordinate coordinate, CoordinateOptions options) {
  String text(double value) {
    var rest = (value.abs() * 10000).round();
    var out = '';
    do {
      out = _makaneyDigits[rest % 33] + out;
      rest ~/= 33;
    } while (rest > 0);
    return out.toUpperCase();
  }

  final Coordinate(:latitude, :longitude) = coordinate;
  bool negative(double value) => (value * 10000).round() < 0;
  return '${negative(latitude) ? '-' : ''}${text(latitude)}'
      '${negative(longitude) ? '-' : '+'}${text(longitude)}';
}

// Natural Area Code

const _nacDigits = '0123456789BCDFGHJKLMNPQRSTVWXZ';

final _nac = () {
  const digits = '([$_nacDigits]+)';
  return [
    RegExp('^\\s*$digits(?:\\s*,\\s*|\\s+)$digits\\s*\$'),
    RegExp('^\\s*X:?\\s*$digits(?:\\s*,\\s*|\\s+)Y:?\\s*$digits\\s*\$'),
  ];
}();

Coordinate? parseNaturalAreaCode(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final text = input.toUpperCase();
  for (final pattern in _nac) {
    final match = pattern.firstMatch(text);
    if (match == null) continue;
    double value(String digits) {
      var value = 0.0, size = 1.0;
      for (final digit in digits.split('')) {
        size /= 30;
        value += _nacDigits.indexOf(digit) * size;
      }
      return value;
    }

    return _coordinate(value(match.group(1)!), value(match.group(2)!));
  }
  return null;
}

String formatNaturalAreaCode(Coordinate coordinate, CoordinateOptions options) {
  String text(double value) {
    var out = '';
    for (var i = 0; i < 8; i++) {
      value *= 30;
      out += _nacDigits[value.floor()];
      value -= value.floor();
    }
    return out;
  }

  final (x, y) = _position(coordinate);
  return 'X: ${text(x)}\nY: ${text(y)}';
}

// Open Location Code (Plus Codes)

const _olcDigits = '23456789CFGHJMPQRVWX';

final _olc = RegExp('^([$_olcDigits]{2,8})(0*)\\+((?:[$_olcDigits]{2,})?)\$');

/// Kurze Codes (`GQ+22`) brauchen einen Ort dazu: [completePlusCode].
Coordinate? parseOpenLocationCode(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final match = _olc.firstMatch(input.trim().toUpperCase());
  if (match == null) return null;
  final pairs = match.group(1)!, zeros = match.group(2)!;
  final rest = match.group(3)!;
  if (pairs.length + zeros.length != 8 || pairs.length.isOdd) return null;
  if (zeros.isNotEmpty && rest.isNotEmpty) return null;
  final digits = [
    for (final digit in (pairs + rest).split('')) _olcDigits.indexOf(digit),
  ];
  if (digits[0] >= 9 || digits[1] >= 18) return null;
  var latitude = -90.0, longitude = -180.0;
  var height = 400.0, width = 400.0;
  for (var i = 0; i < min(digits.length, 10); i += 2) {
    height /= 20;
    width /= 20;
    latitude += digits[i] * height;
    longitude += digits[i + 1] * width;
  }
  for (final digit in digits.skip(10).take(5)) {
    height /= 5;
    width /= 4;
    latitude += digit ~/ 4 * height;
    longitude += digit % 4 * width;
  }
  return validCoordinate(latitude + height / 2, longitude + width / 2);
}

String formatOpenLocationCode(
  Coordinate coordinate,
  CoordinateOptions options,
) {
  // Ganze Zahlen in der kleinsten Einheit, sonst sammeln sich Rundungsfehler.
  // Zehn Ziffern in Paaren, danach vier im Gitter aus 5 mal 4 Feldern.
  const latUnits = 8000 * 625, lonUnits = 8000 * 256;
  var lat = ((coordinate.latitude + 90) * latUnits + 1e-6).floor();
  var lon = ((coordinate.longitude + 180) * lonUnits + 1e-6).floor();
  lat = lat.clamp(0, 180 * latUnits - 1);
  lon %= 360 * lonUnits;
  var out = '';
  for (var i = 0; i < 4; i++) {
    out = _olcDigits[lat % 5 * 4 + lon % 4] + out;
    lat ~/= 5;
    lon ~/= 4;
  }
  for (var i = 0; i < 5; i++) {
    out = _olcDigits[lat % 20] + _olcDigits[lon % 20] + out;
    lat ~/= 20;
    lon ~/= 20;
  }
  return '${out.substring(0, 8)}+${out.substring(8)}';
}

final _shortOlc = RegExp(
  '^((?:[$_olcDigits]{2}){0,3})\\+((?:[$_olcDigits]{2,})?)\$',
);

/// Der volle Plus Code zu [code] in Großbuchstaben. Einem kurzen Code fehlen
/// vorn 2 bis 8 Zeichen; gemeint ist das so benannte Feld, das [near] am
/// nächsten liegt. `null` = kein Plus Code.
String? completePlusCode(String code, Coordinate near) {
  final text = code.trim().toUpperCase();
  const options = CoordinateOptions();
  if (parseOpenLocationCode(text, options, whole: true) != null) return text;
  final match = _shortOlc.firstMatch(text);
  if (match == null || text == '+') return null;
  final missing = 8 - match.group(1)!.length;
  final place = formatOpenLocationCode(near, options);
  final center = parseOpenLocationCode(
    place.substring(0, missing) + text,
    options,
    whole: true,
  );
  if (center == null) return null;
  // So groß ist das Feld, das die fehlenden Zeichen benennen.
  final size = 400 / pow(20, missing ~/ 2);
  var Coordinate(:latitude, :longitude) = center;
  if (near.latitude + size / 2 < latitude && latitude - size >= -90) {
    latitude -= size;
  } else if (near.latitude - size / 2 > latitude && latitude + size <= 90) {
    latitude += size;
  }
  // Über die Datumsgrenze hinweg ist es nicht weiter als sonst.
  final east = (longitude - near.longitude + 540) % 360 - 180;
  if (east > size / 2) longitude -= size;
  if (east < -size / 2) longitude += size;
  final full = formatOpenLocationCode(
    normalizeCoordinate(latitude, longitude),
    options,
  );
  return full.substring(0, missing + text.length);
}

/// Kürzt den vollen Plus Code [code], wenn [near] nah genug liegt. Wie bei
/// Google zählen 0,3 Feldbreiten, damit der kurze Code auch von einem etwas
/// anderen Bezugsort aus stimmt. `null` = lässt sich nicht kürzen.
String? shortenPlusCode(String code, Coordinate near) {
  if (code.contains('0')) return null;
  final center = parseOpenLocationCode(
    code,
    const CoordinateOptions(),
    whole: true,
  );
  if (center == null) return null;
  final east = (center.longitude - near.longitude + 540) % 360 - 180;
  final distance = max((center.latitude - near.latitude).abs(), east.abs());
  for (final (size, length) in const [(0.0025, 8), (0.05, 6), (1.0, 4)]) {
    if (distance < size * 0.3) return code.substring(length);
  }
  return null;
}
