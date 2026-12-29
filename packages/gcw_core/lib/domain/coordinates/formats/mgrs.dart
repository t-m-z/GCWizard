/// Militärisches Gitter MGRS: UTM mit Buchstaben für Quadrate von 100 km.
library;

import '../../../src/coords_types.dart';
import '../fixed_number.dart';
import 'utm.dart';
import 'values.dart';

const _columns = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
const _rows = 'ABCDEFGHJKLMNPQRSTUV';
const _bands = 'CDEFGHJKLMNPQRSTUVWX';

/// Kleinster Nordwert je Breitenband in 100 km (NGA). Die Zeilen wiederholen
/// sich alle 2.000 km, erst das Band macht sie eindeutig.
const _firstNorthing = [
  ...[11, 20, 28, 37, 46, 55, 64, 73, 82, 91],
  ...[0, 8, 17, 26, 35, 44, 53, 62, 70, 79],
];

final _pattern = RegExp(
  r'^\s*(\d{1,2})\s?([C-HJ-NP-X])\s?([A-HJ-NP-Z][A-HJ-NP-V])\s*'
  r'(?:([\d.]+)\s+([\d.]+)|(\d+))\s*$',
  caseSensitive: false,
);

Coordinate? parseMgrs(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final match = _pattern.firstMatch(input);
  if (match == null) return null;
  final zone = int.parse(match.group(1)!);
  if (zone < 1 || zone > 60) return null;
  final band = match.group(2)!.toUpperCase();
  final square = match.group(3)!.toUpperCase();
  var east = match.group(4), north = match.group(5);
  if (match.group(6) case final digits?) {
    if (digits.length.isOdd || digits.length > 10) return null;
    east = digits.substring(0, digits.length ~/ 2);
    north = digits.substring(digits.length ~/ 2);
  }
  final easting = _meters(east!), northing = _meters(north!);
  if (easting == null || northing == null) return null;

  final column = _columns.indexOf(square[0]) - (zone - 1) % 3 * 8 + 1;
  if (column < 1 || column > 8) return null;
  var row = (_rows.indexOf(square[1]) - (zone.isEven ? 5 : 0)) % 20;
  while (row < _firstNorthing[_bands.indexOf(band)]) {
    row += 20;
  }
  final coordinate = utmToCoordinate(
    Utm(zone, band, column * 100000 + easting, row * 100000 + northing),
    options.ellipsoid,
  );
  return validCoordinate(coordinate.latitude, coordinate.longitude);
}

/// Ohne Punkt zählen die Ziffern von vorn: `123` sind 12.300 m.
double? _meters(String digits) =>
    double.tryParse(digits.contains('.') ? digits : digits.padRight(5, '0'));

String formatMgrs(Coordinate coordinate, CoordinateOptions options) {
  if (coordinate.latitude < -80 || coordinate.latitude > 84) {
    return outsideFormat;
  }
  final Utm(:lonZone, :latZone, :easting, :northing) = coordinateToUtm(
    coordinate,
    options.ellipsoid,
  );
  final column = _columns[((lonZone - 1) * 8 + easting ~/ 100000 - 1) % 24];
  final row = _rows[(northing ~/ 100000 + (lonZone.isEven ? 5 : 0)) % 20];
  String text(double value) =>
      formatFixed(value % 100000, integers: 1, min: 1, max: 4);
  return '$lonZone$latZone $column$row ${text(easting)} ${text(northing)}';
}
