/// Koordinatenformate: Typen, Suche und Parse-Hilfen (TL-114–119, EXT-022).
///
/// Die **Liste** der Formate steht nicht mehr hier, sondern entsteht aus den
/// Beitragsdateien (`tools/**/contrib/coordinate_formats.dart`) über den
/// Generator. Damit ist ein neues Format ein Eintrag im Tool-Ordner (T1).
///
/// Das Eingabe-Widget kennt keine Formate; es liest `coordinateFormats` und
/// rendert die Teilfelder. Ein neues Format braucht keine UI-Änderung.
/// Liste und `coordinateFormatByKey` stehen in `lib/catalogs.dart`, nicht
/// hier: `src/` importiert keine generierten Dateien (ARC-030).
library;

import 'coords_types.dart';
import 'result.dart';

// Typen bleiben über `gcw_core.dart` erreichbar; hier nur weiterreichen.
export 'coords_types.dart';

/// Wert eines Koordinatenfeldes: der Text und wie er zu lesen ist.
final class CoordinateValue {
  final String fieldId;
  final CoordinateFormatInfo format;
  final CoordinateOptions options;
  final String text;
  const CoordinateValue(this.fieldId, this.format, this.options, this.text);

  /// Das Ellipsoid aus `ellipsoidField`, ohne dieses Feld WGS84.
  Ellipsoid get ellipsoid => options.ellipsoid;

  /// Die Koordinate oder ein Fehler an genau diesem Feld.
  Result<Coordinate> read() {
    final parsed = parseCoordinate(format, text.trim(), options);
    return parsed != null
        ? Ok(parsed)
        : Err(AppException(format.errorKey, fields: {'field': fieldId}));
  }
}

/// Versucht die ganze Eingabe; im Präfix-Modus auch immer kürzere Anfänge.
Coordinate? parseCoordinate(
  CoordinateFormatInfo format,
  String input, [
  CoordinateOptions? options,
]) {
  options ??= format.options();
  final whole = format.parse(input, options, whole: true);
  if (whole != null || format.parseMode == CoordinateParseMode.whole) {
    return whole;
  }
  final tokens = coordinateTokens(input);
  for (var length = tokens.length - 1; length > 0; length--) {
    final parsed = format.parse(
      tokens.take(length).join(' '),
      options,
      whole: true,
    );
    if (parsed != null) return parsed;
  }
  return null;
}

/// Ein Treffer der Formaterkennung.
typedef RecognizedCoordinate = ({
  CoordinateFormatInfo format,
  Coordinate coordinate,
});

/// Formate, die [text] lesen können, in der Reihenfolge von [formats]
/// (EXT-012, COMP-004). Von den Gradschreibweisen zählt nur der erste Treffer:
/// Sie überschneiden sich, `52 12 20 12` sind Grad und Minuten. Treffer
/// außerhalb des Gebiets eines Formats zählen nur, wenn es keine anderen gibt.
List<RecognizedCoordinate> recognizeCoordinates(
  List<CoordinateFormatInfo> formats,
  String text,
) {
  final found = <RecognizedCoordinate>[];
  var degrees = false;
  for (final format in formats) {
    final prefix = format.parseMode == CoordinateParseMode.prefix;
    if ((prefix && degrees) || !format.mayRead(text)) continue;
    final coordinate = format.parse(text, format.options(), whole: !prefix);
    if (coordinate == null) continue;
    degrees |= prefix;
    found.add((format: format, coordinate: coordinate));
  }
  final likely = [
    for (final hit in found)
      if (hit.format.covers(hit.coordinate)) hit,
  ];
  return likely.isEmpty ? found : likely;
}
