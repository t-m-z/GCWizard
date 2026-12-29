/// Umrechnung zwischen Bezugssystemen (Helmert-Transformation mit sieben
/// Parametern), übernommen aus der alten App.
library;

import 'dart:math';

import '../../src/coordinate.dart';
import '../../src/ellipsoid.dart';

/// Drehung in Bogensekunden, Verschiebung in Metern, Maßstab.
final class DatumShift {
  final String from;
  final double ex, ey, ez, dx, dy, dz, m;
  const DatumShift(
    this.from,
    this.ex,
    this.ey,
    this.ez,
    this.dx,
    this.dy,
    this.dz,
    this.m,
  );
}

/// Gauß-Krüger-Systeme GK 1 bis GK 5 nach WGS84.
const gaussKruegerShifts = [
  DatumShift(
    'Bessel 1841',
    -1.040,
    -0.350,
    3.080,
    582.0,
    105.0,
    414.0,
    8.3e-6,
  ), // GK 1: DHDN 1995
  DatumShift(
    'Bessel 1841',
    -0.202,
    -0.045,
    2.455,
    598.1,
    73.7,
    418.2,
    6.7e-6,
  ), // GK 2: DHDN 2001
  DatumShift(
    'Bessel 1841',
    -0.105,
    -0.013,
    2.378,
    584.8,
    67.0,
    400.3,
    10.29e-6,
  ), // GK 3: Nord-Deutschland
  DatumShift(
    'Bessel 1841',
    0.796,
    0.052,
    3.601,
    590.5,
    69.5,
    411.6,
    8.3e-6,
  ), // GK 4: Mittel-Deutschland
  DatumShift(
    'Bessel 1841',
    -0.894,
    -0.068,
    1.563,
    597.1,
    71.4,
    412.1,
    7.58e-6,
  ), // GK 5: Süd-Deutschland
];

/// Bezugssysteme nach WGS84; die Reihenfolge ist die der alten App.
///
/// Maßgeblich ist die EPSG-Datenbank. Danach haben S42/83 1995 (EPSG:1674) und
/// IRL 1965 (EPSG:1641) andere Drehwinkel als in der alten App. Für ED50 fehlt
/// dort ein Eintrag mit diesen Werten; mit dem umgekehrten Vorzeichen der alten
/// App lägen sie 15 m neben den anderen Einträgen für ED50, so nur 1 bis 6 m.
const datumShifts = [
  DatumShift(
    'Bessel 1841',
    -0.202,
    -0.045,
    2.455,
    598.1,
    73.7,
    418.2,
    6.7e-6,
  ), // DHDN (Potsdam) 2001
  DatumShift(
    'Bessel 1841',
    -1.04,
    -0.35,
    3.08,
    582.0,
    105.0,
    414.0,
    8.3e-6,
  ), // DHDN (Potsdam) 1995
  DatumShift(
    'Krasovsky 1940',
    -0.02,
    0.25,
    0.13,
    24.0,
    -123.0,
    -94.0,
    1.1e-6,
  ), // S42/83 (Pulkowo) 1995
  DatumShift(
    'Krasovsky 1940',
    0.063,
    0.247,
    0.041,
    24.9,
    -126.4,
    -93.2,
    1.01e-6,
  ), // S42/83 (Pulkowo) 2001
  DatumShift(
    'Bessel 1841',
    -5.137,
    -1.474,
    -5.297,
    577.326,
    90.129,
    463.919,
    2.423e-6,
  ), // MGI
  DatumShift(
    'Bessel 1841',
    0.0,
    0.0,
    0.0,
    674.374,
    15.056,
    405.346,
    0.0e-6,
  ), // LV95
  DatumShift(
    'Airy 1830',
    -0.1502,
    -0.247,
    -0.8421,
    446.448,
    -125.157,
    542.06,
    -20.4894e-6,
  ), // OSGB36
  DatumShift(
    'Airy Modified',
    1.042,
    0.214,
    0.631,
    482.53,
    -130.596,
    564.557,
    8.15e-6,
  ), // IRL 1965
  DatumShift(
    'Hayford 1924',
    0.4,
    -0.2,
    0.4,
    -102.0,
    -102.0,
    -129.0,
    2.5e-6,
  ), // ED50
  DatumShift(
    'Clarke 1866',
    0.0,
    0.0,
    0.0,
    -8.0,
    160.0,
    176.0,
    0.0e-6,
  ), // Clarke 1866
];

/// Bezugssysteme zur Auswahl; `null` ist WGS84 selbst.
final Map<String, DatumShift?> datums = {
  'wgs84': null,
  'dhdn_2001': datumShifts[0],
  'dhdn_1995': datumShifts[1],
  'mgi': datumShifts[4],
  'lv95': datumShifts[5],
  's42_2001': datumShifts[3],
  's42_1995': datumShifts[2],
  'osgb36': datumShifts[6],
  'irl_1965': datumShifts[7],
  'ed50': datumShifts[8],
  'nad27': datumShifts[9],
};

/// Rechnet [coord] vom System der Verschiebung nach WGS84 um, mit [back]
/// umgekehrt.
Coordinate shiftDatum(
  Coordinate coord,
  DatumShift shift, {
  required bool back,
}) {
  final other = ellipsoidByName(shift.from)!;
  final source = back ? Ellipsoid.wgs84 : other;
  final target = back ? other : Ellipsoid.wgs84;
  final sign = back ? -1.0 : 1.0;

  final lat = coord.latitudeInRad;
  final lon = coord.longitudeInRad;
  final n = source.a / sqrt(1 - source.e2 * sin(lat) * sin(lat));
  final point = (
    n * cos(lat) * cos(lon),
    n * cos(lat) * sin(lon),
    n * source.b * source.b / (source.a * source.a) * sin(lat),
  );

  double rad(double seconds) => sign * seconds * pi / 180.0 / 3600.0;
  final ex = rad(shift.ex), ey = rad(shift.ey), ez = rad(shift.ez);
  (double, double, double) rotate((double, double, double) v) => (
    v.$1 + ez * v.$2 - ey * v.$3,
    -ez * v.$1 + v.$2 + ex * v.$3,
    ey * v.$1 - ex * v.$2 + v.$3,
  );
  final moved = rotate(point);
  final offset = rotate((sign * shift.dx, sign * shift.dy, sign * shift.dz));
  final scale = 1 + sign * shift.m;
  final x = (moved.$1 + offset.$1) * scale;
  final y = (moved.$2 + offset.$2) * scale;
  final z = (moved.$3 + offset.$3) * scale;

  final a = target.a, b = target.b, e2 = target.e2;
  final s = sqrt(x * x + y * y);
  final t = atan(z * a / (s * b));
  return Coordinate(
    radianToDeg(
      atan(
        (z + e2 * a * a / b * pow(sin(t), 3)) / (s - e2 * a * pow(cos(t), 3)),
      ),
    ),
    // `atan2`: Die alte App nahm `atan(y / x)` und verlegte Punkte jenseits
    // von 90° Ost oder West auf die andere Seite der Erde.
    radianToDeg(atan2(y, x)),
  );
}
