/// Lamberts winkeltreue Kegelprojektion (Frankreich, Belgien, Europa) und das
/// darauf liegende Gitter der französischen Waldbrandabwehr (DFCI).
///
/// Formeln nach EPSG Guidance Note 7-2, Abschnitt „Lambert Conic Conformal“;
/// Werte aus der EPSG-Datenbank.
library;

import 'dart:math';

import '../../../src/coords_types.dart';
import '../datum_shift.dart';
import 'values.dart';

final class _Lambert {
  final double lon0, lat0, lat1, lat2, x0, y0, scale;

  /// Bezugssystem, wenn es nicht (fast) mit WGS84 übereinstimmt.
  final DatumShift? datum;

  const _Lambert(
    this.lon0,
    this.lat0,
    this.lat1,
    this.lat2,
    this.x0,
    this.y0, {
    this.scale = 1,
    this.datum,
  });
}

/// Zonen CC42 bis CC50 von Lambert-93.
_Lambert _zone(int latitude) => _Lambert(
  3,
  latitude.toDouble(),
  latitude - 0.75,
  latitude + 0.75,
  1700000,
  (latitude - 41) * 1000000 + 200000,
);

final _systems = <String, _Lambert>{
  // EPSG:2154
  '93': const _Lambert(3, 46.5, 49, 44, 700000, 6600000),
  // EPSG:3812
  '2008': const _Lambert(
    4.359215833333335,
    50.79781500000001,
    49.833333333333336,
    51.16666666666667,
    649328,
    665262,
  ),
  // EPSG:3034
  'etrs89lcc': const _Lambert(10, 52, 35, 65, 4000000, 2800000),
  // EPSG:31370 mit dem Bezugssystem Belge 1972 (EPSG:15929). Die alte App ließ
  // es weg und lag gut 100 m daneben.
  '72': const _Lambert(
    4.367486666666666,
    90,
    51.16666723333333,
    49.8333339,
    150000.013,
    5400088.438,
    datum: DatumShift(
      'International 1924',
      -0.3366,
      0.457,
      -1.8422,
      -106.8686,
      52.2978,
      -103.7239,
      -1.2747e-6,
    ),
  ),
  // EPSG:3942 bis EPSG:3950
  for (var latitude = 42; latitude <= 50; latitude++)
    '93_cc$latitude': _zone(latitude),
  // EPSG:27572, Nullmeridian von Paris
  'ntf': const _Lambert(
    2.33722917,
    46.8,
    46.8,
    46.8,
    600000,
    2200000,
    scale: 0.99987742,
    datum: DatumShift('Clarke 1880 IGN', 0, 0, 0, -168, -60, 320, 0),
  ),
};

const _prefix = 'coords_lambert_';

final lambertSubtypes = [
  for (final key in _systems.keys)
    CoordinateSubtype('$_prefix$key', 'coord.lambert.$key'),
];

/// Kegel zu einem System: Exponent, Maßstab, Abstand des Ursprungs.
final class _Cone {
  final _Lambert system;
  final Ellipsoid ellipsoid;
  late final double e = sqrt(ellipsoid.e2);
  late final double n;
  late final double f;
  late final double r0 = _radius(degToRadian(system.lat0));

  _Cone(this.system, this.ellipsoid) {
    final lat1 = degToRadian(system.lat1), lat2 = degToRadian(system.lat2);
    n = lat1 == lat2
        ? sin(lat1)
        : (log(_m(lat1)) - log(_m(lat2))) / (log(_t(lat1)) - log(_t(lat2)));
    f = _m(lat1) / (n * pow(_t(lat1), n));
  }

  double _m(double lat) =>
      cos(lat) / sqrt(1 - ellipsoid.e2 * sin(lat) * sin(lat));

  double _t(double lat) =>
      tan(pi / 4 - lat / 2) /
      pow((1 - e * sin(lat)) / (1 + e * sin(lat)), e / 2);

  double _radius(double lat) =>
      ellipsoid.a * f * pow(max(_t(lat), 0.0), n) * system.scale;

  (double, double) forward(Coordinate point) {
    final r = _radius(point.latitudeInRad);
    final turn = normalizeLongitude(point.longitude - system.lon0);
    final theta = n * degToRadian(turn);
    return (system.x0 + r * sin(theta), system.y0 + r0 - r * cos(theta));
  }

  Coordinate? reverse(double x, double y) {
    final dx = x - system.x0, dy = r0 - (y - system.y0);
    final r = sqrt(dx * dx + dy * dy);
    final t = pow(r / (ellipsoid.a * f * system.scale), 1 / n);
    var lat = pi / 2 - 2 * atan(t);
    for (var i = 0; i < 20; i++) {
      final sine = e * sin(lat);
      lat = pi / 2 - 2 * atan(t * pow((1 - sine) / (1 + sine), e / 2));
    }
    // Der Kegel hat eine Lücke: Dort liegt keine Koordinate.
    final turn = radianToDeg(atan2(dx, dy) / n);
    if (turn.abs() > 180) return null;
    return validCoordinate(
      radianToDeg(lat),
      normalizeLongitude(system.lon0 + turn),
    );
  }
}

final _cones = <(String, String), _Cone>{};

_Cone _cone(String key, CoordinateOptions options) {
  final system = _systems[key]!;
  final ellipsoid = switch (system.datum) {
    final datum? => ellipsoidByName(datum.from)!,
    null => options.ellipsoid,
  };
  return _cones[(key, ellipsoid.name)] ??= _Cone(system, ellipsoid);
}

(double, double) _toLambert(
  Coordinate coordinate,
  String key,
  CoordinateOptions options,
) {
  final cone = _cone(key, options);
  final datum = cone.system.datum;
  return cone.forward(
    datum == null ? coordinate : shiftDatum(coordinate, datum, back: true),
  );
}

Coordinate? _fromLambert(
  double x,
  double y,
  String key,
  CoordinateOptions options,
) {
  final cone = _cone(key, options);
  final point = cone.reverse(x, y);
  final datum = cone.system.datum;
  return point == null || datum == null
      ? point
      : shiftDatum(point, datum, back: false);
}

String _key(CoordinateOptions options) =>
    options.subtype!.substring(_prefix.length);

Coordinate? parseLambert(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final values = parseNumbers(input, 'XY');
  return values == null
      ? null
      : _fromLambert(values[0], values[1], _key(options), options);
}

String formatLambert(Coordinate coordinate, CoordinateOptions options) {
  final (x, y) = _toLambert(coordinate, _key(options), options);
  return 'X: $x\nY: $y';
}

/// Spalten und Zeilen von 100 km; I und J gibt es nicht.
const _dfciLetters = 'ABCDEFGHKLMN';

final _dfci = RegExp(
  r'^([A-HK-N])([B-HK-N])(?:([02468])([02468])(?:([A-HKL])(\d)(?:\.([1-5]))?)?)?$',
);

/// Je Ziffer die Lage im Feld von 2 km: vier Viertel und die Mitte.
const _dfciQuarters = {
  '1': (0.25, 0.75),
  '2': (0.75, 0.75),
  '3': (0.75, 0.25),
  '4': (0.25, 0.25),
};

/// Liefert die Mitte des Feldes.
Coordinate? parseDfciGrid(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final match = _dfci.firstMatch(input.trim().toUpperCase());
  if (match == null) return null;
  var x = _dfciLetters.indexOf(match.group(1)!) * 100000.0;
  var y = _dfciLetters.indexOf(match.group(2)!) * 100000.0 + 1500000;
  var size = 100000.0;
  if (match.group(3) case final column?) {
    size = 20000;
    x += int.parse(column) / 2 * size;
    y += int.parse(match.group(4)!) / 2 * size;
  }
  if (match.group(5) case final column?) {
    size = 2000;
    x += _dfciLetters.indexOf(column) * size;
    y += int.parse(match.group(6)!) * size;
  }
  final (dx, dy) = _dfciQuarters[match.group(7)] ?? (0.5, 0.5);
  return _fromLambert(x + dx * size, y + dy * size, 'ntf', options);
}

String formatDfciGrid(Coordinate coordinate, CoordinateOptions options) {
  final (x, y) = _toLambert(coordinate, 'ntf', options);
  if (x < 0 || x >= 1200000 || y < 1600000 || y >= 2700000) {
    return outsideFormat;
  }
  final column = (x % 20000) ~/ 2000, row = (y % 20000) ~/ 2000;
  // Vier Viertel; das Quadrat von 1 km in der Mitte heißt 5.
  final dx = x % 2000, dy = y % 2000;
  final middle = dx >= 500 && dx < 1500 && dy >= 500 && dy < 1500;
  final quarter = switch ((dx < 1000, dy < 1000)) {
    _ when middle => 5,
    (true, false) => 1,
    (false, false) => 2,
    (false, true) => 3,
    (true, true) => 4,
  };
  return '${_dfciLetters[x ~/ 100000]}${_dfciLetters[(y - 1500000) ~/ 100000]}'
      '${2 * (x % 100000 ~/ 20000)}${2 * (y % 100000 ~/ 20000)}'
      '${_dfciLetters[column]}$row.$quarter';
}
