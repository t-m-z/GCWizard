/// Beitrag des Koordinaten-Tools: die Formate (EXT-022).
///
/// Warum hier und nicht in `src/coords.dart`? Ein neues Format soll **im
/// Tool-Ordner** entstehen (T1). Der Generator sammelt alle Dateien mit diesem
/// Namen und baut daraus `coordinateFormats`. Deshalb exportiert diese Datei
/// eine Liste mit festem Namen statt einer zentralen Registrierung.
///
/// Die Reihenfolge ist die der Erkennung beim Einfügen (EXT-012, TL-114):
/// Genaue Schreibweisen stehen vor ungenauen. Lesen und Schreiben eines Formats
/// liegen unter `lib/domain/coordinates/formats/`.
library;

import '../../../../domain/coordinates/formats/degrees.dart';
import '../../../../domain/coordinates/formats/gauss_krueger.dart';
import '../../../../domain/coordinates/formats/utm.dart';
import '../../../../src/coords_types.dart';

/// Name ist Vertrag mit `tool/gen.dart` – nicht umbenennen.
final List<CoordinateFormatInfo> coordinateFormatsContributions = [
  const CoordinateFormatInfo(
    'coords_dms',
    'coord.dms',
    parseDms,
    formatDms,
    parseMode: CoordinateParseMode.prefix,
    parts: [
      CoordinatePart('latDir', 'coord.part.latDir'),
      CoordinatePart('latDeg', 'coord.part.latDeg', numeric: true),
      CoordinatePart('latMin', 'coord.part.latMin', numeric: true),
      CoordinatePart('latSec', 'coord.part.latSec', numeric: true),
      CoordinatePart('lonDir', 'coord.part.lonDir'),
      CoordinatePart('lonDeg', 'coord.part.lonDeg', numeric: true),
      CoordinatePart('lonMin', 'coord.part.lonMin', numeric: true),
      CoordinatePart('lonSec', 'coord.part.lonSec', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_dmm',
    'coord.dmm',
    parseDmm,
    formatDmm,
    parseMode: CoordinateParseMode.prefix,
    parts: [
      CoordinatePart('latDir', 'coord.part.latDir'),
      CoordinatePart('latDeg', 'coord.part.latDeg', numeric: true),
      CoordinatePart('latMin', 'coord.part.latMin', numeric: true),
      CoordinatePart('lonDir', 'coord.part.lonDir'),
      CoordinatePart('lonDeg', 'coord.part.lonDeg', numeric: true),
      CoordinatePart('lonMin', 'coord.part.lonMin', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_dec',
    'coord.dec',
    parseDec,
    formatDec,
    parseMode: CoordinateParseMode.prefix,
  ),
  const CoordinateFormatInfo(
    'coords_utm',
    'coord.utm',
    parseUtm,
    formatUtm,
    parts: [
      CoordinatePart('lonZone', 'coord.part.lonZone', numeric: true),
      CoordinatePart('latZone', 'coord.part.latZone'),
      CoordinatePart('east', 'coord.part.east', numeric: true),
      CoordinatePart('north', 'coord.part.north', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_gausskrueger',
    'coord.gausskrueger',
    parseGaussKrueger,
    formatGaussKrueger,
    subtypes: gaussKruegerSubtypes,
    parts: [
      CoordinatePart('easting', 'coord.part.easting', numeric: true),
      CoordinatePart('northing', 'coord.part.northing', numeric: true),
    ],
  ),
];
