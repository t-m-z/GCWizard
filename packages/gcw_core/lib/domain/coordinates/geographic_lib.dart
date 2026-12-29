/// Geodäten und Loxodromen auf dem Ellipsoid nach Charles Karney (GeographicLib, MIT/X11).
///
/// Übernommene Dart-Portierung der alten App. Sie enthält nur die Teile, die
/// migrierte Tools brauchen. Die Dateien unter `geographic_lib/` folgen der Vorlage in
/// Java und C++ und behalten deren Namen und Aufbau.
library;

import 'dart:math';

import '../../src/coordinate.dart';
import '../../src/ellipsoid.dart';

part 'geographic_lib/aux_angle.dart';
part 'geographic_lib/aux_latitude.dart';
part 'geographic_lib/d_aux_latitude.dart';
part 'geographic_lib/elliptic_function.dart';
part 'geographic_lib/geo_math.dart';
part 'geographic_lib/geodesic.dart';
part 'geographic_lib/geodesic_data.dart';
part 'geographic_lib/geodesic_line.dart';
part 'geographic_lib/geodesic_mask.dart';
part 'geographic_lib/math.dart';
part 'geographic_lib/pair.dart';
part 'geographic_lib/rhumb.dart';

GeodesicData geodeticInverse(
  Coordinate coords1,
  Coordinate coords2,
  Ellipsoid ellipsoid,
) {
  return _Geodesic(ellipsoid.a, ellipsoid.f).inverse(
    coords1.latitude,
    coords1.longitude,
    coords2.latitude,
    coords2.longitude,
  );
}

GeodesicData geodeticDirect(
  Coordinate coord,
  double bearing,
  double distance,
  Ellipsoid ellipsoid, [
  bool arcmode = false,
]) {
  return _Geodesic(
    ellipsoid.a,
    ellipsoid.f,
  ).direct(coord.latitude, coord.longitude, bearing, arcmode, distance);
}

/// Fläche eines Vielecks aus Geodäten in Quadratmetern, von den beiden Seiten
/// die kleinere. Positiv, wenn [points] gegen den Uhrzeigersinn laufen.
double polygonArea(List<Coordinate> points, Ellipsoid ellipsoid) {
  final geodesic = _Geodesic(ellipsoid.a, ellipsoid.f);
  final whole = geodesic.ellipsoidArea();
  // Je Seite die Fläche bis zum Äquator. Wer dabei einen Pol umrundet, kreuzt
  // den Nullmeridian eine ungerade Zahl von Malen.
  var sum = 0.0;
  var crossings = 0;
  for (final (i, from) in points.indexed) {
    final to = points[(i + 1) % points.length];
    sum += geodesic
        .inverse(
          from.latitude,
          from.longitude,
          to.latitude,
          to.longitude,
          outmask: _GeodesicMask.DISTANCE | _GeodesicMask.AREA,
        )
        .S12;
    final turn = _GeoMath.AngDiff(from.longitude, to.longitude);
    final lon1 = _GeoMath.AngNormalize(from.longitude);
    final lon2 = _GeoMath.AngNormalize(to.longitude);
    if (turn > 0 && ((lon1 < 0 && lon2 >= 0) || (lon1 > 0 && lon2 == 0))) {
      crossings++;
    } else if (turn < 0 && lon1 >= 0 && lon2 < 0) {
      crossings++;
    }
  }
  sum = sum.remainder(whole);
  if (crossings.isOdd) sum += (sum < 0 ? 1 : -1) * whole / 2;
  sum = -sum;
  if (sum > whole / 2) return sum - whole;
  return sum <= -whole / 2 ? sum + whole : sum;
}

({double s12, double azi12}) rhumbInverse(
  Coordinate from,
  Coordinate to,
  Ellipsoid ellipsoid,
) => _Rhumb(
  ellipsoid.a,
  ellipsoid.f,
).inverse(from.latitude, from.longitude, to.latitude, to.longitude);

/// `lon2` ist `NaN`, wenn die Loxodrome über einen Pol hinausführt.
({double lat2, double lon2}) rhumbDirect(
  Coordinate from,
  double bearing,
  double distance,
  Ellipsoid ellipsoid,
) => _Rhumb(
  ellipsoid.a,
  ellipsoid.f,
).direct(from.latitude, from.longitude, bearing, distance);

/// Maschinengenauigkeit für `double` (2^-52).
const double _practicalEpsilon = 2.220446049250313e-16;

double _cot(double a) => cos(a) / sin(a);
double _acot(double a) => atan(1.0 / a);

// [1] Karney sketch retro-azimuthal projection: https://gis.stackexchange.com/questions/131628/direct-geodesic-with-point-2-azimuth/131695#131695
// [2] Karney explanation: https://gis.stackexchange.com/questions/487848/algorithm-for-retro-azimuthal-projection?noredirect=1#comment795761_487848
// [3] Spherical solution: https://en.wikipedia.org/wiki/Solution_of_triangles#Two_sides_and_non-included_angle_given_(spherical_SSA)
// [4] Theoretical basis/Newton equation; Karney (2011): http://arxiv.org/abs/1102.1215
// [5] Karney Matlab code: https://gis.stackexchange.com/a/488090/160294
// Note (MAL 01/2025): Due to limitation mentioned in SSA [3] as well as with polar points, this is currently not quite perfect
//     Therefore should not used stand-alone atm which is the reason, that is currently combined with the old
//     interval arithmetics approach
Coordinate reverseAzimuthalProjection(
  Coordinate coord,
  double bearing,
  double distance,
  Ellipsoid ellipsoid,
) {
  var betaDeg = bearing;
  if (betaDeg > 180) {
    betaDeg = 360 - betaDeg;
  }

  // implementing [5]
  var deg = pi / 180;
  var s12 = distance;
  var azi2 = (bearing + 180) * deg;
  var bet1 = atan((1 - ellipsoid.f) * tan(coord.latitudeInRad));
  var sig12 = (s12 / ellipsoid.a);
  // % Solve the SSA problem following Wikipedia [3]
  var omg12 = asin(sin(sig12) * sin(azi2) / cos(bet1));
  var azi1 =
      2 *
      _acot(
        _cot((omg12 + azi2) / 2.0) *
            sin((pi / 2.0 - bet1 + sig12) / 2.0) /
            sin((pi / 2.0 - bet1 - sig12) / 2),
      );

  // % Solve the trig problem on the auxiliary sphere to give sig12
  double _lat2 = double.nan, _lon2 = double.nan;
  var delta = double.nan;
  int cnt = 0;
  do {
    var azi0 = asin(sin(azi1) * cos(bet1));
    // Two possible signs for bet2 -- try both
    var _bet2 = acos(sin(azi0) / sin(azi2));
    var _dazi1 = double.nan;
    for (int i in [-1, 1]) {
      var bet2 = _bet2 * i;
      var sig1 = atan2(sin(bet1), cos(azi1) * cos(bet1)) / deg;
      var sig2 = atan2(sin(bet2), cos(azi2) * cos(bet2)) / deg;
      sig12 = sig2 - sig1;

      // Solve the direct problem to give s12x
      // Keine Lösung auf der Hilfskugel: Der Aufrufer sucht dann anders weiter.
      if (!azi1.isFinite || !sig12.isFinite) {
        return const Coordinate(double.nan, double.nan);
      }
      var directData = geodeticDirect(
        coord,
        azi1 / deg,
        normalizeLongitude(sig12),
        ellipsoid,
        true,
      );
      var lat2 = directData.lat2;
      var s12x = directData.s12;
      var m12 = directData.m12;
      bet2 = atan((1 - ellipsoid.f) * tan(lat2 * deg));
      var w2 = sqrt(1 - ellipsoid.e2 * cos(bet2) * cos(bet2));
      // % The correction to azi1, see Eq (79) of [4]
      var dazi1 =
          -(s12x - s12) /
          (m12 * tan(azi2) -
              ellipsoid.a * w2 / (tan(azi1) * tan(bet2) * cos(azi2)));

      if (_dazi1.isNaN || dazi1.abs() < _dazi1.abs()) {
        _dazi1 = dazi1;
        _lat2 = directData.lat2;
        _lon2 = directData.lon2;
      }
    }

    azi1 = azi1 + _dazi1;
    delta = _dazi1;
  } while (++cnt <= 20 && delta.abs() > 1e-10);

  return Coordinate(_lat2, _lon2);
}
