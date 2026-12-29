/// Bausteine, die mehrere Formate brauchen: Zahlenpaare lesen, Bereich prüfen.
library;

import '../../../src/coords_types.dart';

/// Steht statt einer Ausgabe, wenn das Format an diesem Ort nicht gilt.
const outsideFormat = '–';

const _number = r'-?\d*\.?\d+\.?';

/// Zwei oder drei Zahlen, ohne Beschriftung (`1 2`, `1, 2`) oder mit den
/// Buchstaben aus [labels] (`X: 1 Y: 2`, auch ohne Doppelpunkt und Leerraum).
List<double>? parseNumbers(String input, String labels) {
  final plain = List.filled(
    labels.length,
    '($_number)',
  ).join(r'(?:\s*,\s*|\s+)');
  final labelled = labels
      .split('')
      .map((label) => '$label\\s*:?\\s*($_number)')
      .join(r'\s*,?\s*');
  for (final pattern in [plain, labelled]) {
    final match = RegExp(
      '^\\s*$pattern\\s*\$',
      caseSensitive: false,
    ).firstMatch(input);
    if (match == null) continue;
    return [
      for (var i = 1; i <= labels.length; i++) double.parse(match.group(i)!),
    ];
  }
  return null;
}

/// Die Koordinate, wenn es sie gibt; sonst `null`.
Coordinate? validCoordinate(double latitude, double longitude) =>
    latitude.abs() <= 90 && longitude.abs() <= 180
    ? Coordinate(latitude, longitude)
    : null;

/// Breite für Mercator-Karten: Die Pole liegen dort im Unendlichen.
double mercatorLatitude(double latitude) =>
    latitude.clamp(-89.999999, 89.999999);
