/// Zahlen- und Buchstabencodes der Reverse-Wherigos von Waldmeister,
/// 10Y-Waldmeister, day1976 und Hebi63, übernommen aus der alten App.
library;

import '../../../src/coords_types.dart';
import 'values.dart';

final _threeNumbers = RegExp(
  r'^\s*(\d{1,6})(?:\s*,\s*|\s+)(\d{1,6})(?:\s*,\s*|\s+)(\d{1,6})\s*$',
);

/// Drei Zahlen zu je sechs Stellen; führende Nullen dürfen fehlen.
List<String>? _sixDigits(String input) {
  final match = _threeNumbers.firstMatch(input);
  return match == null
      ? null
      : [for (var i = 1; i <= 3; i++) match.group(i)!.padLeft(6, '0')];
}

String _lines(String digits) =>
    '${digits.substring(0, 6)}\n${digits.substring(6, 12)}\n'
    '${digits.substring(12)}';

// Waldmeister

/// Wo die Stellen stehen, je Variante für die Zahlen A, B und C. Kleine
/// Buchstaben sind Stellen der Breite, große der Länge (a = erste Stelle);
/// `+` ist das Vorzeichen, `1` und `2` sind die Prüfziffern.
const _layouts = ['eAa+FgEc1DbHBG2dfC', 'gDc+CbaH1EAFdG2efB'];

/// Gewichte der beiden Prüfziffern je Variante.
const _weights = [
  (
    {'+': 2, 'a': 4, 'c': 7, 'e': 8, 'g': 5, 'A': 6, 'E': 9, 'F': 3},
    {'b': 6, 'd': 5, 'f': 9, 'B': 2, 'C': 7, 'D': 8, 'G': 3, 'H': 4},
  ),
  (
    {'+': 2, 'a': 9, 'b': 5, 'c': 4, 'g': 8, 'C': 3, 'D': 6, 'H': 7},
    {'d': 2, 'e': 5, 'f': 9, 'A': 6, 'B': 7, 'E': 8, 'F': 4, 'G': 3},
  ),
];

int _checkDigit(Map<String, int> weights, Map<String, int> digits) {
  final sum = weights.entries.fold(
    0,
    (sum, entry) => sum + entry.value * digits[entry.key]!,
  );
  return switch (11 - sum % 11) {
    10 => 0,
    11 => 5,
    final digit => digit,
  };
}

String _writeWaldmeister(Coordinate coordinate) {
  // Fünf Nachkommastellen, abgeschnitten.
  String text(double value, int length) =>
      '${((value.abs() + 1e-12) * 100000).floor()}'.padLeft(length, '0');
  final lat = text(coordinate.latitude, 7);
  final lon = text(coordinate.longitude, 8);
  final south = coordinate.latitude < 0, west = coordinate.longitude < 0;
  final digits = {
    for (final (i, digit) in lat.split('').indexed)
      String.fromCharCode(0x61 + i): int.parse(digit),
    for (final (i, digit) in lon.split('').indexed)
      String.fromCharCode(0x41 + i): int.parse(digit),
    '+': 1 + (south ? 1 : 0) + (west ? 2 : 0),
  };
  final variant = (digits['f']! + digits['G']!) % 2;
  digits['1'] = _checkDigit(_weights[variant].$1, digits);
  digits['2'] = _checkDigit(_weights[variant].$2, digits);
  return _layouts[variant].split('').map((key) => digits[key]).join();
}

Coordinate? _readWaldmeister(String text) {
  final values = [for (final digit in text.split('')) int.parse(digit)];
  final variant = (values[13] + values[16]) % 2;
  final digits = {
    for (final (i, key) in _layouts[variant].split('').indexed) key: values[i],
  };
  if (digits['1'] != _checkDigit(_weights[variant].$1, digits) ||
      digits['2'] != _checkDigit(_weights[variant].$2, digits)) {
    return null;
  }
  final sign = digits['+']! - 1;
  if (sign < 0 || sign > 3) return null;
  double number(String keys) =>
      int.parse(keys.split('').map((key) => digits[key]).join()) / 100000;
  final lat = number('abcdefg'), lon = number('ABCDEFGH');
  return validCoordinate(sign.isOdd ? -lat : lat, sign >= 2 ? -lon : lon);
}

Coordinate? parseWaldmeister(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final numbers = _sixDigits(input);
  return numbers == null ? null : _readWaldmeister(numbers.join());
}

String formatWaldmeister(Coordinate coordinate, CoordinateOptions options) =>
    _lines(_writeWaldmeister(coordinate));

// 10Y-Waldmeister: B und C vertauscht, jede Stelle um ihre Nummer verschoben.

String _swap(String digits) =>
    digits.substring(0, 6) + digits.substring(12) + digits.substring(6, 12);

String _shift(String digits, int sign) => [
  for (final (i, digit) in digits.split('').indexed)
    (int.parse(digit) + sign * (i + 1)) % 10,
].join();

Coordinate? parse10YWaldmeister(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final numbers = _sixDigits(input);
  return numbers == null
      ? null
      : _readWaldmeister(_swap(_shift(numbers.join(), -1)));
}

String format10YWaldmeister(Coordinate coordinate, CoordinateOptions options) =>
    _lines(_shift(_swap(_writeWaldmeister(coordinate)), 1));

// day1976: Zahlen zur Basis 36, die Stellen von Breite und Länge gemischt.

final _day1976 = RegExp(r'^\s*([\da-z]{5})(?:\s*,\s*|\s+)([\da-z]{5})\s*$');

/// Stellen von Breite und Länge im Code `s1…s5 t1…t5`.
const _day1976Latitude = [2, 4, 5, 6, 9];
const _day1976Longitude = [0, 1, 3, 7, 8];

Coordinate? parseDay1976(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final match = _day1976.firstMatch(input.toLowerCase());
  if (match == null) return null;
  final text = match.group(1)! + match.group(2)!;
  double number(List<int> places) =>
      int.parse(places.map((i) => text[i]).join(), radix: 36) / 100000;
  return validCoordinate(
    number(_day1976Latitude) - 90,
    number(_day1976Longitude) - 180,
  );
}

/// Die letzte Stelle wiederholt die vorletzte, so machen es die Codes in den
/// Beispielen der alten App. Dadurch weicht der Ort bis zu 40 m ab.
String formatDay1976(Coordinate coordinate, CoordinateOptions options) {
  final out = List.filled(10, '');
  void write(double value, List<int> places) {
    final text = (value * 100000).floor().toRadixString(36).padLeft(5, '0');
    for (var i = 0; i < 4; i++) {
      out[places[i]] = text[i];
    }
    out[places[4]] = text[3];
  }

  write(coordinate.latitude + 90, _day1976Latitude);
  write(coordinate.longitude + 180, _day1976Longitude);
  return '${out.take(5).join()}\n${out.skip(5).join()}';
}

// Hebi63: Grad und Minuten; jede Stelle ist zur vorigen addiert.

Coordinate? parseHebi63(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final numbers = _sixDigits(input);
  if (numbers == null) return null;
  final values = [
    for (final digit in numbers.join().split('')) int.parse(digit),
  ];
  final digits = [
    for (var i = 1; i < values.length; i++) (values[i] - values[i - 1]) % 10,
  ];
  int number(int from, int to) => int.parse(digits.sublist(from, to).join());
  final latMinutes = number(3, 8), lonMinutes = number(12, 17);
  if (latMinutes >= 60000 || lonMinutes >= 60000) return null;
  final lat = number(1, 3) + latMinutes / 60000;
  final lon = (digits[9] < 5 ? 0 : 100) + number(10, 12) + lonMinutes / 60000;
  return validCoordinate(
    digits[0] < 5 ? lat : -lat,
    digits[8] < 5 ? -lon : lon,
  );
}

/// Von den möglichen Codes einer Koordinate immer derselbe: Die Ziffern, die
/// nur kleiner oder größer als 5 sein müssen, sind die der alten App.
String formatHebi63(Coordinate coordinate, CoordinateOptions options) {
  final lat = (coordinate.latitude.abs() * 60000).round();
  final lon = (coordinate.longitude.abs() * 60000).round();
  String angle(int value, int width) =>
      '${value ~/ 60000}'.padLeft(width, '0') +
      '${value % 60000}'.padLeft(5, '0');
  final longitude = angle(lon, 3);
  final digits =
      '5${coordinate.latitude < 0 ? 9 : 4}${angle(lat, 2)}'
      '${coordinate.longitude < 0 ? 4 : 6}'
      '${longitude[0] == '0' ? 1 : 6}${longitude.substring(1)}';
  var sum = 0;
  return _lines(
    [for (final digit in digits.split('')) sum = (sum + int.parse(digit)) % 10]
        .join(),
  );
}
