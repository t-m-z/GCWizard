/// Mehrere Koordinaten auf einmal lesen; der erste Fehler gewinnt.
library;

import '../../src/coords.dart';
import '../../src/result.dart';

Result<List<Coordinate>> readCoordinates(List<CoordinateValue> values) {
  final coordinates = <Coordinate>[];
  for (final value in values) {
    switch (value.read()) {
      case Ok(:final value):
        coordinates.add(value);
      case Err(:final error):
        return Err(error);
    }
  }
  return Ok(coordinates);
}

/// Erkennt das Format von [text]. Anders als beim Einfügen muss alles zur
/// Koordinate gehören, damit eine zweite nicht unbemerkt wegfällt. Ein Ort
/// außerhalb des Gebiets seines Formats zählt nur, wenn sonst nichts passt.
Coordinate? readCoordinateText(
  String text,
  List<CoordinateFormatInfo> formats, [
  Ellipsoid ellipsoid = Ellipsoid.wgs84,
]) {
  Coordinate? outside;
  for (final format in formats) {
    if (!format.mayRead(text)) continue;
    final found = format.parse(
      text.trim(),
      format.options(null, ellipsoid),
      whole: true,
    );
    if (found == null) continue;
    if (format.covers(found)) return found;
    outside ??= found;
  }
  return outside;
}

/// Eine Koordinate je Zeile, das Format erkennt jede Zeile für sich. Leere
/// Zeilen zählen nicht.
Result<List<Coordinate>> readCoordinateLines(
  String text,
  String field,
  List<CoordinateFormatInfo> formats, [
  Ellipsoid ellipsoid = Ellipsoid.wgs84,
]) {
  final coordinates = <Coordinate>[];
  for (final line in text.split(RegExp(r'[\r\n]+'))) {
    if (line.trim().isEmpty) continue;
    final found = readCoordinateText(line, formats, ellipsoid);
    if (found == null) {
      return Err(
        AppException(
          'error_coordinate_line',
          fields: {'field': field, 'line': line.trim()},
        ),
      );
    }
    coordinates.add(found);
  }
  return Ok(coordinates);
}
