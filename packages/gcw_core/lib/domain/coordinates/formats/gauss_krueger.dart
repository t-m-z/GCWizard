/// Gauß-Krüger-Koordinaten (GK 1 bis GK 5), übernommen aus der alten App.
/// Rechts- und Hochwert beziehen sich auf das Bessel-Ellipsoid; die Umrechnung
/// nach WGS84 hängt vom gewählten System ab.
library;

import 'dart:math';

import '../../../src/coords_types.dart';
import '../datum_shift.dart';

const gaussKruegerSubtypes = [
  CoordinateSubtype('coords_gausskrueger_gk1', 'coord.gausskrueger.gk1'),
  CoordinateSubtype('coords_gausskrueger_gk2', 'coord.gausskrueger.gk2'),
  CoordinateSubtype('coords_gausskrueger_gk3', 'coord.gausskrueger.gk3'),
  CoordinateSubtype('coords_gausskrueger_gk4', 'coord.gausskrueger.gk4'),
  CoordinateSubtype('coords_gausskrueger_gk5', 'coord.gausskrueger.gk5'),
];

DatumShift _shift(CoordinateOptions options) =>
    gaussKruegerShifts[gaussKruegerSubtypes.indexWhere(
      (s) => s.key == options.subtype,
    )];

final _bessel = ellipsoidByName('Bessel 1841')!;

final _patterns = [
  RegExp(r'^\s*(?<e>[-\d.]+)(?:\s*,\s*|\s+)(?<n>[-\d.]+)\s*$'),
  RegExp(r'^\s*[RrXx]:?\s*(?<e>[-\d.]+)\s*,?\s*[HhYy]:?\s*(?<n>[-\d.]+)\s*$'),
];

Coordinate? parseGaussKrueger(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  for (final pattern in _patterns) {
    final match = pattern.firstMatch(input);
    if (match == null) continue;
    final easting = double.tryParse(match.namedGroup('e')!);
    final northing = double.tryParse(match.namedGroup('n')!);
    if (easting == null || northing == null) return null;
    final coordinate = gaussKruegerToCoordinate(
      easting,
      northing,
      _shift(options),
    );
    final valid =
        coordinate.latitude.abs() <= 90 && coordinate.longitude.abs() <= 180;
    return valid ? coordinate : null;
  }
  return null;
}

String formatGaussKrueger(Coordinate coordinate, CoordinateOptions options) {
  final (easting, northing) = coordinateToGaussKrueger(
    coordinate,
    _shift(options),
  );
  return 'R: $easting\nH: $northing';
}

(double easting, double northing) coordinateToGaussKrueger(
  Coordinate coord,
  DatumShift shift,
) {
  final newCoord = shiftDatum(coord, shift, back: true);
  double a = _bessel.a;
  double b = _bessel.b;
  double e2 = _bessel.e2;

  double L = newCoord.longitude;
  int L0 = 15;
  for (int i = 6; i <= 12; i += 3) {
    if ((L - i).abs() < 1.5) {
      L0 = i;
      break;
    }
  }

  double B = newCoord.latitudeInRad;
  double l = degToRadian(L - L0);
  double N = a / sqrt(1 - e2 * sin(B) * sin(B));
  double _n = sqrt(a * a / (b * b) * e2 * cos(B) * cos(B));
  double t = tan(B);

  double n = (a - b) / (a + b);
  double _a =
      (a + b) / 2.0 * (1.0 + 1.0 / 4.0 * n * n + 1.0 / 64.0 * pow(n, 4));
  double _b = -3.0 / 2.0 * n + 9.0 / 16.0 * n * n * n - 3.0 / 32.0 * pow(n, 5);
  double _c = 15.0 / 16.0 * n * n - 15.0 / 32.0 * pow(n, 4);
  double _d = -35.0 / 48.0 * n * n * n + 105.0 / 256.0 * pow(n, 5);
  double _e = 315.0 / 512.0 * pow(n, 4);

  double BL =
      _a *
      (B +
          _b * sin(2 * B) +
          _c * sin(4 * B) +
          _d * sin(6 * B) +
          _e * sin(8 * B));
  double p1 = t / 2.0 * N * cos(B) * cos(B) * l * l;
  double q1 =
      t /
      24.0 *
      N *
      pow(cos(B), 4) *
      (5 - t * t + 9 * _n * _n + 4 * pow(_n, 4)) *
      pow(l, 4);

  double H = BL + p1 + q1;

  double p2 = N * cos(B) * l;
  double q2 = N / 6.0 * pow(cos(B), 3) * (1 - t * t + _n * _n) * l * l * l;

  double R = p2 + q2 + 500000 + L0 / 3.0 * 1000000;

  return (R, H);
}

Coordinate gaussKruegerToCoordinate(double R, double H, DatumShift shift) {
  double a = _bessel.a;
  double b = _bessel.b;
  double e2 = _bessel.e2;

  double n = (a - b) / (a + b);
  double _a = (a + b) / 2.0 * (1 + 1.0 / 4.0 * n * n + 1.0 / 64.0 * pow(n, 4));
  double _b =
      3.0 / 2.0 * n - 27.0 / 32.0 * n * n * n - 269.0 / 512.0 * pow(n, 5);
  double _c = 21.0 / 16.0 * n * n - 55.0 / 32.0 * pow(n, 4);
  double _d = 151.0 / 96.0 * n * n * n - 417.0 / 128.0 * pow(n, 5);
  double _e = 1097.0 / 512.0 * pow(n, 4);
  int y0 = (R / 1000000.0).floor();
  int L0 = (R / 1000000.0).floor() * 3;
  double Y = R - y0 * 1000000 - 500000;

  double B0 = H / _a;
  double BF =
      B0 +
      _b * sin(2 * B0) +
      _c * sin(4 * B0) +
      _d * sin(6 * B0) +
      _e * sin(8 * B0);

  double NF = a / sqrt(1 - e2 * sin(BF) * sin(BF));
  double _nF = sqrt(a * a / (b * b) * e2 * cos(BF) * cos(BF));
  double tF = tan(BF);

  double B1 = tF / 2.0 / (NF * NF) * (-1 - (_nF * _nF)) * Y * Y;
  double B2 =
      tF /
      24.0 /
      pow(NF, 4) *
      (5 +
          3 * tF * tF +
          6 * _nF * _nF -
          6 * tF * tF * _nF * _nF -
          4 * pow(_nF, 4) -
          9 * tF * tF * pow(_nF, 4)) *
      pow(Y, 4);
  double B = radianToDeg(BF + B1 + B2);

  double L1 = 1.0 / NF / cos(BF) * Y;
  double L2 =
      1.0 /
      6.0 /
      pow(NF, 3) /
      cos(BF) *
      (-1 - 2 * tF * tF - _nF * _nF) *
      Y *
      Y *
      Y;
  double L = L0 + radianToDeg(L1 + L2);

  return shiftDatum(Coordinate(B, L), shift, back: false);
}
