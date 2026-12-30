/// Koordinaten, Wegpunkte und Zeichenbefehle im Skript.
library;

import '../../src/coords_types.dart';
import '../coordinates/center.dart';
import '../coordinates/datum_shift.dart';
import '../coordinates/formats/degrees.dart';
import '../coordinates/formats/dutch_grid.dart';
import '../coordinates/formats/gauss_krueger.dart';
import '../coordinates/formats/geocodes.dart';
import '../coordinates/formats/geohex.dart';
import '../coordinates/formats/lambert.dart';
import '../coordinates/formats/mapcode.dart';
import '../coordinates/formats/mercator.dart';
import '../coordinates/formats/mgrs.dart';
import '../coordinates/formats/reverse_wherigo.dart';
import '../coordinates/formats/swiss_grid.dart';
import '../coordinates/formats/utm.dart';
import '../coordinates/formats/xyz.dart';
import '../coordinates/geodesy.dart';
import 'state.dart';
import 'values.dart';

const _wgs84 = Ellipsoid.wgs84;

double _dmm(Object degrees, Object minutes) =>
    _degrees(toInteger(degrees), 0, toReal(minutes), 60);

double _dms(Object degrees, Object minutes, Object seconds) =>
    _degrees(toInteger(degrees), toInteger(minutes), toReal(seconds), 3600);

/// Der erste Teil, der nicht 0 ist, bestimmt das Vorzeichen.
double _degrees(int degrees, int minutes, double rest, int divisor) {
  if (minutes.abs() >= 60 || !(rest.abs() < 60)) throw ScriptError.range;
  final negative = degrees != 0
      ? degrees < 0
      : (minutes != 0 ? minutes < 0 : rest < 0);
  final value = degrees.abs() + minutes.abs() / 60 + rest.abs() / divisor;
  return negative ? -value : value;
}

/// Tausendstel der kleinsten Einheit, einmal gerundet: nie `60.000`.
int _thousandths(double value, int units) {
  if (!(value.abs() < 1e6)) throw ScriptError.range;
  return (value.abs() * units * 1000).round();
}

String _writeDmm(double value) {
  final rest = _thousandths(value, 60);
  return '${value < 0 && rest > 0 ? '-' : ''}${rest ~/ 60000}° '
      "${(rest % 60000 / 1000).toStringAsFixed(3)}' ";
}

String _writeDms(double value) {
  final rest = _thousandths(value, 3600);
  return '${value < 0 && rest > 0 ? '-' : ''}${rest ~/ 3600000}° '
      "${rest % 3600000 ~/ 60000}' "
      '${(rest % 60000 / 1000).toStringAsFixed(3)}"';
}

ScriptFunction _drawing(
  int arguments,
  void Function(ScriptState state, List<double> values) draw,
) => (
  arguments: arguments,
  call: (state, args) {
    draw(state, [for (final arg in args) toInteger(arg).toDouble()]);
    return '';
  },
);

final scriptCoordinateFunctions = <String, ScriptFunction>{
  'GETLAT': (arguments: 0, call: (state, _) => Real(state.latitude)),
  'GETLON': (arguments: 0, call: (state, _) => Real(state.longitude)),
  'SETLAT': (
    arguments: 1,
    call: (state, args) {
      state.latitude = coordinateOf(args[0], 0).latitude;
      return '';
    },
  ),
  'SETLON': (
    arguments: 1,
    call: (state, args) {
      state.longitude = coordinateOf(0, args[0]).longitude;
      return '';
    },
  ),
  'WGS84': (
    arguments: 2,
    call: (_, args) =>
        formatDmm(coordinateOf(args[0], args[1]), const CoordinateOptions()),
  ),
  'DMMTODEC': (arguments: 2, call: (_, args) => Real(_dmm(args[0], args[1]))),
  'DMSTODEC': (
    arguments: 3,
    call: (_, args) => Real(_dms(args[0], args[1], args[2])),
  ),
  'DECTODMM': (arguments: 1, call: (_, args) => _writeDmm(toReal(args[0]))),
  'DECTODMS': (arguments: 1, call: (_, args) => _writeDms(toReal(args[0]))),
  'DMMTODMS': (
    arguments: 2,
    call: (_, args) => _writeDms(_dmm(args[0], args[1])),
  ),
  'DMSTODMM': (
    arguments: 3,
    call: (_, args) => _writeDmm(_dms(args[0], args[1], args[2])),
  ),
  'DISTANCE': (
    arguments: 4,
    call: (_, args) => Real(
      distanceBearing(
        coordinateOf(args[0], args[1]),
        coordinateOf(args[2], args[3]),
        _wgs84,
      ).distance,
    ),
  ),
  'BEARING': (
    arguments: 4,
    call: (_, args) => Real(
      distanceBearing(
        coordinateOf(args[0], args[1]),
        coordinateOf(args[2], args[3]),
        _wgs84,
      ).bearingAToB,
    ),
  ),
  // Breite, Länge, Entfernung, Winkel.
  'PROJECTION': (
    arguments: 4,
    call: (state, args) {
      final start = coordinateOf(args[0], args[1]);
      final distance = toReal(args[2]), bearing = toReal(args[3]);
      if (!distance.isFinite || !bearing.isFinite) throw ScriptError.range;
      state.moveTo(projection(start, bearing, distance, _wgs84));
      return '';
    },
  ),
  'CENTERTWOPOINTS': (
    arguments: 4,
    call: (state, args) {
      state.moveTo(
        centerOfTwo(
          coordinateOf(args[0], args[1]),
          coordinateOf(args[2], args[3]),
          _wgs84,
        ).center,
      );
      return '';
    },
  ),
  'CENTERTHREEPOINTS': (
    arguments: 6,
    call: (state, args) {
      final a = coordinateOf(args[0], args[1]);
      final b = coordinateOf(args[2], args[3]);
      final c = coordinateOf(args[4], args[5]);
      state.pending = () async => state.moveTo(
        (await centerOfThree(
          a,
          b,
          c,
          _wgs84,
          checkpoint: state.ctx.checkpoint,
        )).center,
      );
      return '';
    },
  ),
  'CONVERTTO': (
    arguments: 1,
    call: (state, args) =>
        ScriptList(_convertTo(toInteger(args[0]), state.coordinate)),
  ),
  'CONVERTFROM': (
    arguments: 2,
    call: (state, args) {
      final target = _convertFrom(toWhole(args[0]), toList(args[1]).items);
      if (target == null) throw ScriptError.coordinateFormat;
      state.moveTo(coordinateOf(Real(target.latitude), Real(target.longitude)));
      return '';
    },
  ),

  // Wegpunkte, der erste hat die Nummer 1.
  'WPTSADD': (
    arguments: 2,
    call: (state, args) {
      if (state.waypoints.length >= maxScriptWaypoints) {
        throw ScriptError.tooLarge;
      }
      state.waypoints.add(coordinateOf(args[0], args[1]));
      return '';
    },
  ),
  'WPTSCLEAR': (
    arguments: 0,
    call: (state, _) {
      state.waypoints.clear();
      return '';
    },
  ),
  'WPTSCOUNT': (arguments: 0, call: (state, _) => state.waypoints.length),
  'WPTSLAT': (
    arguments: 1,
    call: (state, args) => Real(_waypoint(state, args[0]).latitude),
  ),
  'WPTSLON': (
    arguments: 1,
    call: (state, args) => Real(_waypoint(state, args[0]).longitude),
  ),
  // 0: Mittelwert der Koordinaten, sonst der Schwerpunkt.
  'WPTSCENTER': (
    arguments: 1,
    call: (state, args) {
      if (state.waypoints.isEmpty) throw ScriptError.range;
      final center = toReal(args[0]) == 0
          ? arithmeticMean(state.waypoints)
          : centerOfGravity(state.waypoints);
      if (center == null) throw ScriptError.range;
      state.moveTo(center);
      return '';
    },
  ),

  // Zeichnen
  'STROKE': _drawing(1, (state, v) {
    if (v[0] < 0) throw ScriptError.range;
    state.drawing.stroke = v[0] == 0 ? 1 : v[0];
  }),
  'FILL': _drawing(1, (state, v) => state.drawing.fill = v[0] != 0),
  // Zeichnungen sind immer geglättet.
  'ANTIALIAS': _drawing(1, (_, _) {}),
  'COLOR': (
    arguments: 3,
    call: (state, args) {
      final [red, green, blue] = [
        for (final arg in args)
          // Wie in der alten App zählen nur die unteren acht Bit.
          toInteger(arg) % 256,
      ];
      state.drawing.color = 0xFF000000 + red * 0x10000 + green * 0x100 + blue;
      return '';
    },
  ),
  'DOT': _drawing(2, (state, v) => state.drawing.dot(v[0], v[1])),
  'LINE': _drawing(4, (state, v) => state.drawing.line(v[0], v[1], v[2], v[3])),
  'BOX': _drawing(4, (state, v) => state.drawing.box(v[0], v[1], v[2], v[3])),
  'OVAL': _drawing(4, (state, v) => state.drawing.oval(v[0], v[1], v[2], v[3])),
  'CIRCLE': _drawing(3, (state, v) => state.drawing.circle(v[0], v[1], v[2])),
  'ARC': (
    arguments: 5,
    call: (state, args) {
      state.drawing.arc(
        toInteger(args[0]).toDouble(),
        toInteger(args[1]).toDouble(),
        toInteger(args[2]).toDouble(),
        toReal(args[3]),
        toReal(args[4]),
      );
      return '';
    },
  ),
  'TEXT': (
    arguments: 4,
    call: (state, args) {
      final text = toText(args[0]);
      if (text.length > 1000) throw ScriptError.tooLarge;
      state.drawing.text(
        text,
        toInteger(args[1]).toDouble(),
        toInteger(args[2]).toDouble(),
        toInteger(args[3]).toDouble(),
      );
      return '';
    },
  ),
};

const maxScriptWaypoints = 10000;

Coordinate _waypoint(ScriptState state, Object value) {
  final number = toReal(value);
  if (!(number >= 1) || number.floor() > state.waypoints.length) {
    throw ScriptError.range;
  }
  return state.waypoints[number.floor() - 1];
}

/// Formate, deren Text aus einem einzigen Teil besteht.
const _codes = <int, (CoordinateWriter, CoordinateParser)>{
  11: (formatMaidenhead, parseMaidenhead),
  15: (formatGeohash, parseGeohash),
  16: (formatGeo3x3, parseGeo3x3),
  17: (formatGeohex, parseGeohex),
  18: (formatOpenLocationCode, parseOpenLocationCode),
  19: (formatMakaney, parseMakaney),
};

/// Formate aus zwei oder drei Zahlen, die mit Buchstaben beschriftet sind.
(CoordinateWriter, CoordinateParser, String? subtype)? _numbers(int format) =>
    switch (format) {
      5 => (formatXyz, parseXyz, null),
      6 => (formatSwissGrid, parseSwissGrid, null),
      7 => (formatSwissGridPlus, parseSwissGridPlus, null),
      8 => (formatDutchGrid, parseDutchGrid, null),
      12 => (formatMercator, parseMercator, null),
      1093 => _lambert('93'),
      1008 => _lambert('2008'),
      1089 => _lambert('etrs89lcc'),
      1072 => _lambert('72'),
      >= 1042 && <= 1050 => _lambert('93_cc${format - 1000}'),
      >= 1400 && <= 1430 => (
        formatSlippyMap,
        parseSlippyMap,
        'coords_slippymap_${format - 1400}',
      ),
      _ => null,
    };

(CoordinateWriter, CoordinateParser, String) _lambert(String key) =>
    (formatLambert, parseLambert, 'coords_lambert_$key');

/// Die Koordinate im Format mit dieser Nummer: zuerst als Text, danach die
/// einzelnen Teile.
List<Object> _convertTo(int format, Coordinate coordinate) {
  const options = CoordinateOptions();
  if (_codes[format] case (final write, _)) {
    return [write(coordinate, options)];
  }
  if (_numbers(format) case (final write, _, final subtype)) {
    final numbers = [
      for (final match in RegExp(
        r'^[XYZ]: (.+)$',
        multiLine: true,
      ).allMatches(write(coordinate, CoordinateOptions(subtype: subtype))))
        Real(double.parse(match[1]!)),
    ];
    final labelled = format == 5 || format == 8;
    return [
      labelled
          ? [for (final (i, number) in numbers.indexed) '${'XYZ'[i]}: $number']
                .join('\n')
          : numbers.join(' '),
      ...numbers,
    ];
  }
  String north() => coordinate.latitude < 0 ? 'S' : 'N';
  String east() => coordinate.longitude < 0 ? 'W' : 'E';
  switch (format) {
    case 1:
      List<Object> parts(double value) {
        final degrees = value.abs().floor();
        return [degrees, Real((value.abs() - degrees) * 60)];
      }

      final lat = '${north()} ${_writeDmm(coordinate.latitude.abs()).trim()}';
      final lon = '${east()} ${_writeDmm(coordinate.longitude.abs()).trim()}';
      return [
        '$lat $lon',
        lat,
        north(),
        ...parts(coordinate.latitude),
        lon,
        east(),
        ...parts(coordinate.longitude),
      ];
    case 2:
      List<Object> parts(double value) {
        final degrees = value.abs().floor();
        final rest = (value.abs() - degrees) * 60;
        return [degrees, rest.floor(), Real((rest - rest.floor()) * 60)];
      }

      final lat = '${north()} ${_writeDms(coordinate.latitude.abs())}';
      final lon = '${east()} ${_writeDms(coordinate.longitude.abs())}';
      return [
        '$lat $lon',
        lat,
        north(),
        ...parts(coordinate.latitude),
        lon,
        east(),
        ...parts(coordinate.longitude),
      ];
    case 3:
      final Utm(:lonZone, :latZone, :easting, :northing) = coordinateToUtm(
        coordinate,
        _wgs84,
      );
      return [
        '$lonZone$latZone ${Real(easting)} ${Real(northing)}',
        lonZone,
        latZone,
        Real(easting),
        Real(northing),
      ];
    case 4:
      final parts = formatMgrs(coordinate, options).split(' ');
      if (parts.length != 4) throw ScriptError.coordinateFormat;
      final [zone, square, easting, northing] = parts;
      return [
        parts.join(' '),
        int.parse(zone.substring(0, zone.length - 1)),
        zone.substring(zone.length - 1),
        square,
        Real(double.parse(easting)),
        Real(double.parse(northing)),
      ];
    case >= 901 && <= 905:
      final (easting, northing) = coordinateToGaussKrueger(
        coordinate,
        gaussKruegerShifts[format - 901],
      );
      return [
        '${Real(easting)} ${Real(northing)}',
        Real(easting),
        Real(northing),
      ];
    case 13:
      final text = formatNaturalAreaCode(coordinate, options);
      return [text, for (final line in text.split('\n')) line.substring(3)];
    case 20:
      final text = formatQuadtree(coordinate, options);
      return [
        text.split('').join(' '),
        ScriptList([for (final digit in text.split('')) int.parse(digit)]),
      ];
    case 21:
      final parts = formatWaldmeister(coordinate, options).split('\n');
      final numbers = [for (final part in parts) int.parse(part)];
      return [numbers.join(' '), ...numbers];
    case 22:
      final parts = formatDay1976(coordinate, options).split('\n');
      return [parts.join(' '), ...parts];
    case 2301 || 2302:
      final text = formatMapcode(
        coordinate,
        CoordinateOptions(subtype: _mapcode(format)),
      );
      final space = text.indexOf(' ');
      final territory = space < 0 ? 'AAA' : text.substring(0, space);
      final code = text.substring(space + 1);
      final number = mapcodeTerritoryNumber(territory);
      return ['$code $territory $text $number', code, territory, text, number];
  }
  throw ScriptError.coordinateFormat;
}

String _mapcode(int format) =>
    'coords_mapcode_${format == 2301 ? 'local' : 'international'}';

/// Die Koordinate zu den Teilen in [parts], oder `null`.
Coordinate? _convertFrom(int format, List<Object> parts) {
  void expect(int count) {
    if (parts.length != count) throw ScriptError.argumentCount;
  }

  /// Ohne Exponenten, damit die Formate die Zahl lesen können.
  String number(Object value) => toReal(value).abs() < 1e15
      ? toReal(value).toStringAsFixed(10)
      : throw ScriptError.range;
  int sign(Object value, String positive) =>
      toText(value).trim().toUpperCase() == positive ? 1 : -1;
  Coordinate? checked(double latitude, double longitude) =>
      latitude.abs() <= 90 && longitude.abs() <= 180
      ? Coordinate(latitude, longitude)
      : null;

  if (_codes[format] case (_, final parse)) {
    expect(1);
    return parse(toText(parts[0]), const CoordinateOptions(), whole: true);
  }
  if (_numbers(format) case (_, final parse, final subtype)) {
    expect(format == 5 ? 3 : 2);
    return parse(
      parts.map(number).join(' '),
      CoordinateOptions(subtype: subtype),
      whole: true,
    );
  }
  switch (format) {
    case 1:
      expect(6);
      return checked(
        sign(parts[0], 'N') * _dmm(parts[1], parts[2]),
        sign(parts[3], 'E') * _dmm(parts[4], parts[5]),
      );
    case 2:
      expect(8);
      return checked(
        sign(parts[0], 'N') * _dms(parts[1], parts[2], parts[3]),
        sign(parts[4], 'E') * _dms(parts[5], parts[6], parts[7]),
      );
    case 3:
      expect(4);
      final zone = toInteger(parts[0]);
      final band = toText(parts[1]).trim().toUpperCase();
      if (zone < 1 || zone > 60 || !RegExp(r'^[C-HJ-NP-X]$').hasMatch(band)) {
        return null;
      }
      final result = utmToCoordinate(
        Utm(zone, band, toReal(parts[2]), toReal(parts[3])),
        _wgs84,
      );
      return checked(result.latitude, result.longitude);
    case 4:
      expect(5);
      return parseMgrs(
        '${toInteger(parts[0])}${toText(parts[1])} ${toText(parts[2])} '
        '${_meters(parts[3])} ${_meters(parts[4])}',
        const CoordinateOptions(),
        whole: true,
      );
    case >= 901 && <= 905:
      expect(2);
      final result = gaussKruegerToCoordinate(
        toReal(parts[0]),
        toReal(parts[1]),
        gaussKruegerShifts[format - 901],
      );
      return checked(result.latitude, result.longitude);
    case 13:
      expect(2);
      return parseNaturalAreaCode(
        'X: ${toText(parts[0])}\nY: ${toText(parts[1])}',
        const CoordinateOptions(),
        whole: true,
      );
    case 20:
      expect(1);
      final digits = switch (parts[0]) {
        ScriptList(:final items) => items.join(),
        final value => toText(value).replaceAll(RegExp(r'[\s,]'), ''),
      };
      if (!RegExp(r'^[0-3]+$').hasMatch(digits)) throw ScriptError.type;
      return parseQuadtree(digits, const CoordinateOptions(), whole: true);
    case 21:
      expect(3);
      return parseWaldmeister(
        [for (final part in parts) '${toInteger(part)}'.padLeft(6, '0')]
            .join('\n'),
        const CoordinateOptions(),
        whole: true,
      );
    case 22:
      expect(2);
      return parseDay1976(
        parts.map(toText).join('\n'),
        const CoordinateOptions(),
        whole: true,
      );
    case 2301 || 2302:
      // Code, Gebiet, beides zusammen, Nummer des Gebiets.
      expect(4);
      return parseMapcode(
        '${toText(parts[1])} ${toText(parts[0])}',
        CoordinateOptions(subtype: _mapcode(format)),
        whole: true,
      );
  }
  return null;
}

/// Meter im Quadrat für MGRS, mit führenden Nullen.
String _meters(Object value) {
  final meters = toReal(value);
  if (!(meters >= 0 && meters < 100000)) throw ScriptError.range;
  return meters.toStringAsFixed(4).padLeft(10, '0');
}
