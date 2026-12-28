/// Beitrag des Koordinaten-Tools: die vier Beispielformate (EXT-022).
///
/// Warum hier und nicht in `src/coords.dart`? Ein neues Format soll **im
/// Tool-Ordner** entstehen (T1). Der Generator sammelt alle Dateien mit diesem
/// Namen und baut daraus `coordinateFormats`. Deshalb exportiert diese Datei
/// eine Liste mit festem Namen statt einer zentralen Registrierung.
///
/// Ein weiteres Format = ein weiteres `CoordinateFormatInfo` in dieser Liste
/// (oder eine zweite Beitragsdatei in einem anderen Tool-Ordner).
library;

import '../../../../src/coords_types.dart';

/// Name ist Vertrag mit `tool/gen.dart` – nicht umbenennen.
final List<CoordinateFormatInfo> coordinateFormatsContributions = [
  const CoordinateFormatInfo('coords_dec', 'coord.dec', _parseDec, _formatDec),
  const CoordinateFormatInfo(
    'coords_dmm',
    'coord.dmm',
    _parseDmm,
    _formatDec,
    parts: _dmmParts,
    parseMode: CoordinateParseMode.prefix,
  ),
  const CoordinateFormatInfo(
    'coords_dms',
    'coord.dms',
    _parseDms,
    _formatDec,
    parts: _dmsParts,
  ),
  const CoordinateFormatInfo(
    'coords_gk',
    'coord.gk',
    _parseGk,
    _formatDec,
    parts: [
      CoordinatePart('east', 'coord.part.east', numeric: true),
      CoordinatePart('north', 'coord.part.north', numeric: true),
    ],
    subtypes: ['gk1', 'gk2', 'gk3', 'gk4', 'gk5'],
  ),
];

const _dmmParts = [
  CoordinatePart('latDir', 'coord.part.latDir'),
  CoordinatePart('latDeg', 'coord.part.latDeg', numeric: true),
  CoordinatePart('latMin', 'coord.part.latMin', numeric: true),
  CoordinatePart('lonDir', 'coord.part.lonDir'),
  CoordinatePart('lonDeg', 'coord.part.lonDeg', numeric: true),
  CoordinatePart('lonMin', 'coord.part.lonMin', numeric: true),
];

const _dmsParts = [
  CoordinatePart('latDir', 'coord.part.latDir'),
  CoordinatePart('latDeg', 'coord.part.latDeg', numeric: true),
  CoordinatePart('latMin', 'coord.part.latMin', numeric: true),
  CoordinatePart('latSec', 'coord.part.latSec', numeric: true),
  CoordinatePart('lonDir', 'coord.part.lonDir'),
  CoordinatePart('lonDeg', 'coord.part.lonDeg', numeric: true),
  CoordinatePart('lonMin', 'coord.part.lonMin', numeric: true),
  CoordinatePart('lonSec', 'coord.part.lonSec', numeric: true),
];

/// Beispiel-Format mit Untertypen; die Umrechnung ist bewusst einfach.
(double, double)? _parseGk(String input) {
  final parts = _tokens(input);
  if (parts.length != 2) return null;
  final east = double.tryParse(parts[0]);
  final north = double.tryParse(parts[1]);
  if (east == null || north == null) return null;
  return (east, north);
}

String _formatDec(double lat, double lon) =>
    '${lat.toStringAsFixed(6)}, ${lon.toStringAsFixed(6)}';

List<String> _tokens(String input) => input
    .replaceAll('°', ' ')
    .replaceAll('′', ' ')
    .replaceAll('″', ' ')
    .replaceAll("'", ' ')
    .replaceAll('"', ' ')
    .replaceAll(',', ' ')
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .toList();

/// Dezimal: `50.02057, 8.20575` (auch mit Leerzeichen).
(double, double)? _parseDec(String input) {
  final parts = input
      .split(RegExp(r'[,\s]+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.length != 2) return null;
  final lat = double.tryParse(parts[0]);
  final lon = double.tryParse(parts[1]);
  if (lat == null || lon == null) return null;
  if (lat.abs() > 90 || lon.abs() > 180) return null;
  return (lat, lon);
}

/// DDM: `N 50 01.234 E 008 12.345` (Grad + Dezimalminuten).
(double, double)? _parseDmm(String input) {
  final parts = _tokens(input);
  if (parts.length != 6) return null;
  return _fromDegreesMinutes(parts, seconds: false);
}

/// DMS: `N 50 01 14.04 E 008 12 20.7` (Grad, Minuten, Sekunden).
(double, double)? _parseDms(String input) {
  final parts = _tokens(input);
  if (parts.length != 8) return null;
  return _fromDegreesMinutes(parts, seconds: true);
}

(double, double)? _fromDegreesMinutes(
  List<String> parts, {
  required bool seconds,
}) {
  final latDir = parts[0].toUpperCase();
  final lonDir = parts[seconds ? 4 : 3].toUpperCase();
  if (!'NS'.contains(latDir) || !'EW'.contains(lonDir)) return null;

  final latDeg = int.tryParse(parts[1]);
  final latMin = double.tryParse(parts[2]);
  final lonDeg = int.tryParse(parts[seconds ? 5 : 4]);
  final lonMin = double.tryParse(parts[seconds ? 6 : 5]);
  final latSec = seconds ? double.tryParse(parts[3]) : 0.0;
  final lonSec = seconds ? double.tryParse(parts[7]) : 0.0;
  if (latDeg == null ||
      latMin == null ||
      lonDeg == null ||
      lonMin == null ||
      latSec == null ||
      lonSec == null) {
    return null;
  }
  if (latMin >= 60 || lonMin >= 60 || latSec >= 60 || lonSec >= 60) return null;
  if (latDeg > 90 || lonDeg > 180) return null;

  final lat = latDeg + latMin / 60 + latSec / 3600;
  final lon = lonDeg + lonMin / 60 + lonSec / 3600;
  return (latDir == 'S' ? -lat : lat, lonDir == 'W' ? -lon : lon);
}
