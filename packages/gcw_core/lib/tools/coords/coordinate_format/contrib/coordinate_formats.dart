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
import '../../../../domain/coordinates/formats/dutch_grid.dart';
import '../../../../domain/coordinates/formats/gauss_krueger.dart';
import '../../../../domain/coordinates/formats/geocodes.dart';
import '../../../../domain/coordinates/formats/geohex.dart';
import '../../../../domain/coordinates/formats/lambert.dart';
import '../../../../domain/coordinates/formats/mapcode.dart';
import '../../../../domain/coordinates/formats/mercator.dart';
import '../../../../domain/coordinates/formats/mgrs.dart';
import '../../../../domain/coordinates/formats/reverse_wherigo.dart';
import '../../../../domain/coordinates/formats/s2_cells.dart';
import '../../../../domain/coordinates/formats/swiss_grid.dart';
import '../../../../domain/coordinates/formats/utm.dart';
import '../../../../domain/coordinates/formats/xyz.dart';
import '../../../../src/coords_types.dart';

/// Name ist Vertrag mit `tool/gen.dart` – nicht umbenennen.
final List<CoordinateFormatInfo> coordinateFormatsContributions = [
  const CoordinateFormatInfo(
    'coords_dms',
    'coord.dms',
    parseDms,
    formatDms,
    anyEllipsoid: true,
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
    anyEllipsoid: true,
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
    anyEllipsoid: true,
    parseMode: CoordinateParseMode.prefix,
  ),
  const CoordinateFormatInfo(
    'coords_utm',
    'coord.utm',
    parseUtm,
    formatUtm,
    anyEllipsoid: true,
    parts: [
      CoordinatePart('lonZone', 'coord.part.lonZone', numeric: true),
      CoordinatePart('latZone', 'coord.part.latZone'),
      CoordinatePart('east', 'coord.part.east', numeric: true),
      CoordinatePart('north', 'coord.part.north', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_mgrs',
    'coord.mgrs',
    parseMgrs,
    formatMgrs,
    anyEllipsoid: true,
    parts: [
      CoordinatePart('zone', 'coord.part.zone_band'),
      CoordinatePart('square', 'coord.part.square'),
      CoordinatePart('east', 'coord.part.east', numeric: true),
      CoordinatePart('north', 'coord.part.north', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_reversewhereigo_waldmeister',
    'coord.reversewherigo_waldmeister',
    parseWaldmeister,
    formatWaldmeister,
    errorKey: 'error_coordinate_checksum',
    parts: [
      CoordinatePart('a', 'coord.part.a', numeric: true),
      CoordinatePart('b', 'coord.part.b', numeric: true),
      CoordinatePart('c', 'coord.part.c', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_reversewhereigo_day1976',
    'coord.reversewherigo_day1976',
    parseDay1976,
    formatDay1976,
    parts: [
      CoordinatePart('s', 'coord.part.s'),
      CoordinatePart('t', 'coord.part.t'),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_reversewherigo_10y_waldmeister',
    'coord.reversewherigo_10y_waldmeister',
    parse10YWaldmeister,
    format10YWaldmeister,
    errorKey: 'error_coordinate_checksum',
    parts: [
      CoordinatePart('a', 'coord.part.a', numeric: true),
      CoordinatePart('b', 'coord.part.b', numeric: true),
      CoordinatePart('c', 'coord.part.c', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_xyz',
    'coord.xyz',
    parseXyz,
    formatXyz,
    anyEllipsoid: true,
    parts: [
      CoordinatePart('x', 'coord.part.x', numeric: true),
      CoordinatePart('y', 'coord.part.y', numeric: true),
      CoordinatePart('z', 'coord.part.z', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_reversewherigo_hebi63',
    'coord.reversewherigo_hebi63',
    parseHebi63,
    formatHebi63,
    parts: [
      CoordinatePart('a', 'coord.part.a', numeric: true),
      CoordinatePart('b', 'coord.part.b', numeric: true),
      CoordinatePart('c', 'coord.part.c', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_swissgrid',
    'coord.swissgrid',
    parseSwissGrid,
    formatSwissGrid,
    bareNumbers: true,
    area: (south: 45.5, north: 48.5, west: 5.5, east: 11),
    parts: [
      CoordinatePart('y', 'coord.part.y_east', numeric: true),
      CoordinatePart('x', 'coord.part.x_north', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_swissgridplus',
    'coord.swissgridplus',
    parseSwissGridPlus,
    formatSwissGridPlus,
    bareNumbers: true,
    area: (south: 45.5, north: 48.5, west: 5.5, east: 11),
    parts: [
      CoordinatePart('y', 'coord.part.y_east', numeric: true),
      CoordinatePart('x', 'coord.part.x_north', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_gausskrueger',
    'coord.gausskrueger',
    parseGaussKrueger,
    formatGaussKrueger,
    subtypes: gaussKruegerSubtypes,
    bareNumbers: true,
    area: (south: 45, north: 57, west: 3, east: 17),
    parts: [
      CoordinatePart('easting', 'coord.part.easting', numeric: true),
      CoordinatePart('northing', 'coord.part.northing', numeric: true),
    ],
  ),
  CoordinateFormatInfo(
    'coords_lambert',
    'coord.lambert',
    parseLambert,
    formatLambert,
    subtypes: lambertSubtypes,
    bareNumbers: true,
    area: (south: 41, north: 52, west: -6, east: 11),
    parts: const [
      CoordinatePart('x', 'coord.part.x_east', numeric: true),
      CoordinatePart('y', 'coord.part.y_north', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_dutchgrid',
    'coord.dutchgrid',
    parseDutchGrid,
    formatDutchGrid,
    bareNumbers: true,
    area: (south: 50.5, north: 54, west: 3, east: 7.6),
    parts: [
      CoordinatePart('x', 'coord.part.x_east', numeric: true),
      CoordinatePart('y', 'coord.part.y_north', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_maidenhead',
    'coord.maidenhead',
    parseMaidenhead,
    formatMaidenhead,
  ),
  const CoordinateFormatInfo(
    'coords_mercator',
    'coord.mercator',
    parseMercator,
    formatMercator,
    bareNumbers: true,
    parts: [
      CoordinatePart('y', 'coord.part.y_north', numeric: true),
      CoordinatePart('x', 'coord.part.x_east', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_naturalareacode',
    'coord.naturalareacode',
    parseNaturalAreaCode,
    formatNaturalAreaCode,
    parts: [
      CoordinatePart('x', 'coord.part.x_east'),
      CoordinatePart('y', 'coord.part.y_north'),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_geohex',
    'coord.geohex',
    parseGeohex,
    formatGeohex,
  ),
  const CoordinateFormatInfo(
    'coords_geo3x3',
    'coord.geo3x3',
    parseGeo3x3,
    formatGeo3x3,
  ),
  const CoordinateFormatInfo(
    'coords_openlocationcode',
    'coord.openlocationcode',
    parseOpenLocationCode,
    formatOpenLocationCode,
    errorKey: 'error_coordinate_pluscode',
  ),
  const CoordinateFormatInfo(
    'coords_makaney',
    'coord.makaney',
    parseMakaney,
    formatMakaney,
  ),
  const CoordinateFormatInfo(
    'coords_quadtree',
    'coord.quadtree',
    parseQuadtree,
    formatQuadtree,
  ),
  CoordinateFormatInfo(
    'coords_slippymap',
    'coord.slippymap',
    parseSlippyMap,
    formatSlippyMap,
    subtypes: slippyMapSubtypes,
    defaultSubtype: 'coords_slippymap_10',
    bareNumbers: true,
    parts: const [
      CoordinatePart('x', 'coord.part.x', numeric: true),
      CoordinatePart('y', 'coord.part.y', numeric: true),
    ],
  ),
  const CoordinateFormatInfo(
    'coords_bosch',
    'coord.bosch',
    parseBosch,
    formatBosch,
  ),
  const CoordinateFormatInfo(
    'coords_gars',
    'coord.gars',
    parseGars,
    formatGars,
  ),
  const CoordinateFormatInfo(
    'coords_s2cellshilbert',
    'coord.s2cellshilbert',
    parseS2Cells,
    formatS2Cells,
    subtypes: s2CellsSubtypes,
  ),
  const CoordinateFormatInfo(
    'coords_dfcigrid',
    'coord.dfcigrid',
    parseDfciGrid,
    formatDfciGrid,
  ),
  const CoordinateFormatInfo(
    'coords_mapcode',
    'coord.mapcode',
    parseMapcode,
    formatMapcode,
    subtypes: mapcodeSubtypes,
  ),
  // Zuletzt: Fast jedes Wort ist auch ein Geohash.
  const CoordinateFormatInfo(
    'coords_geohash',
    'coord.geohash',
    parseGeohash,
    formatGeohash,
  ),
];
