// Höhendifferenzverfahren nach Marcq Saint-Hilaire für Planeten
//
// Eingabe:  Datum/Uhrzeit (UTC), Planet, gegißter Ort, Sextantenhöhe,
//           Augenhöhe
// Berechnet: Bildpunkt (GHA, Deklination), Beschickung (Kimmtiefe,
//           Refraktion, Parallaxe), Ho, Hc, Azimut, Höhendifferenz,
//           Leitpunkt und Standlinie.
//
// Planetenbahnen nach den Bahnelementen von Paul Schlyter
// ("How to compute planetary positions") inkl. Jupiter/Saturn-Störungen
// und Lichtlaufzeit. Genauigkeit des Bildpunkts ca. 1–2 Bogenminuten.

import 'dart:math';
import 'package:latlong2/latlong.dart';

enum Planet { venus, mars, jupiter, saturn, sun }

const Map<Planet, String> planets = {
  Planet.venus: 'coords_ellipsoid_venus',
  Planet.jupiter: 'coords_ellipsoid_jupiter',
  Planet.mars: 'coords_ellipsoid_mars',
  Planet.saturn: 'coords_ellipsoid_saturn',
  Planet.sun: 'coords_ellipsoid_sun',
};


/// Bildpunkt des Gestirns
class GeographicalPosition {
  final double rightAscension; // Grad
  final double declination; // Grad
  final double gha; // Greenwicher Stundenwinkel, Grad 0..360
  final double distance; // Entfernung Erde–Planet in AE
  final double horizontalParallax; // Bogenminuten

  const GeographicalPosition({
    required this.rightAscension,
    required this.declination,
    required this.gha,
    required this.distance,
    required this.horizontalParallax,
  });

  /// Bildpunkt als Koordinate (Länge = −GHA)
  LatLng get position => LatLng(declination, _norm180(-gha));
}

class HeightDifferenceResult {
  final GeographicalPosition geographicalPosition;
  final double dip; // Kimmtiefe, Bogenminuten
  final double refraction; // Bogenminuten
  final double parallax; // Höhenparallaxe, Bogenminuten
  final double observedAltitude; // Ho, Grad
  final double computedAltitude; // Hc, Grad
  final double localHourAngle; // LHA, Grad 0..360
  final double azimuth; // Zn, Grad 0..360
  final double intercept; // Ho − Hc in sm; > 0 = zum Bildpunkt hin
  final LatLng interceptPoint; // Leitpunkt
  final LatLng lopPoint1; // Standlinie
  final LatLng lopPoint2;

  const HeightDifferenceResult({
    required this.geographicalPosition,
    required this.dip,
    required this.refraction,
    required this.parallax,
    required this.observedAltitude,
    required this.computedAltitude,
    required this.localHourAngle,
    required this.azimuth,
    required this.intercept,
    required this.interceptPoint,
    required this.lopPoint1,
    required this.lopPoint2,
  });

  bool get towards => intercept >= 0;
}

// ---------------------------------------------------------------------------
// Hilfsfunktionen

double _rad(double deg) => deg * pi / 180.0;
double _deg(double rad) => rad * 180.0 / pi;
double _norm360(double a) => (a % 360 + 360) % 360;
double _norm180(double a) {
  final x = _norm360(a);
  return x > 180 ? x - 360 : x;
}

double _julianDate(DateTime utc) =>
    utc.toUtc().millisecondsSinceEpoch / 86400000.0 + 2440587.5;

/// Punkt in [distanceNm] sm und Kurs [bearing] von [start] (Großkreis).
LatLng _destination(LatLng start, double bearing, double distanceNm) {
  final d = _rad(distanceNm / 60.0);
  final th = _rad(bearing);
  final p1 = _rad(start.latitude);
  final l1 = _rad(start.longitude);
  final p2 = asin(sin(p1) * cos(d) + cos(p1) * sin(d) * cos(th));
  final l2 = l1 + atan2(sin(th) * sin(d) * cos(p1), cos(d) - sin(p1) * sin(p2));
  return LatLng(_deg(p2), _norm180(_deg(l2)));
}

// ---------------------------------------------------------------------------
// Ephemeride

class _Elements {
  final double n, i, w, a, e, m; // Grad bzw. AE
  const _Elements(this.n, this.i, this.w, this.a, this.e, this.m);
}

/// Bahnelemente (Äquinoktium des Datums), d = Tage seit 2000-01-00.0
_Elements _elements(String body, double d) {
  switch (body) {
    case 'sun':
      return _Elements(0, 0, 282.9404 + 4.70935e-5 * d, 1.0,
          0.016709 - 1.151e-9 * d, 356.0470 + 0.9856002585 * d);
    case 'venus':
      return _Elements(76.6799 + 2.46590e-5 * d, 3.3946 + 2.75e-8 * d,
          54.8910 + 1.38374e-5 * d, 0.723330, 0.006773 - 1.302e-9 * d,
          48.0052 + 1.6021302244 * d);
    case 'mars':
      return _Elements(49.5574 + 2.11081e-5 * d, 1.8497 - 1.78e-8 * d,
          286.5016 + 2.92961e-5 * d, 1.523688, 0.093405 + 2.516e-9 * d,
          18.6021 + 0.5240207766 * d);
    case 'jupiter':
      return _Elements(100.4542 + 2.76854e-5 * d, 1.3030 - 1.557e-7 * d,
          273.8777 + 1.64505e-5 * d, 5.20256, 0.048498 + 4.469e-9 * d,
          19.8950 + 0.0830853001 * d);
    case 'saturn':
      return _Elements(113.6634 + 2.38980e-5 * d, 2.4886 - 1.081e-7 * d,
          339.3939 + 2.97661e-5 * d, 9.55475, 0.055546 - 9.499e-9 * d,
          316.9670 + 0.0334442282 * d);
  }
  throw ArgumentError(body);
}

/// Heliozentrische ekliptikale Rechteckkoordinaten (AE).
/// Für 'sun' sind es die geozentrischen Koordinaten der Sonne.
List<double> _heliocentric(String body, double d) {
  final el = _elements(body, d);
  final m = _rad(_norm360(el.m));
  var ecc = m + el.e * sin(m) * (1 + el.e * cos(m));
  for (var k = 0; k < 20; k++) {
    final delta = (ecc - el.e * sin(ecc) - m) / (1 - el.e * cos(ecc));
    ecc -= delta;
    if (delta.abs() < 1e-12) break;
  }
  final xv = el.a * (cos(ecc) - el.e);
  final yv = el.a * sqrt(1 - el.e * el.e) * sin(ecc);
  final v = atan2(yv, xv);
  final r = sqrt(xv * xv + yv * yv);

  final n = _rad(el.n), i = _rad(el.i), vw = v + _rad(el.w);
  var x = r * (cos(n) * cos(vw) - sin(n) * sin(vw) * cos(i));
  var y = r * (sin(n) * cos(vw) + cos(n) * sin(vw) * cos(i));
  var z = r * sin(vw) * sin(i);

  if (body == 'jupiter' || body == 'saturn') {
    final mj = _norm360(_elements('jupiter', d).m);
    final ms = _norm360(_elements('saturn', d).m);
    double s(double a) => sin(_rad(a));
    double c(double a) => cos(_rad(a));

    var lon = _deg(atan2(y, x));
    var lat = _deg(atan2(z, sqrt(x * x + y * y)));
    if (body == 'jupiter') {
      lon += -0.332 * s(2 * mj - 5 * ms - 67.6) -
          0.056 * s(2 * mj - 2 * ms + 21) +
          0.042 * s(3 * mj - 5 * ms + 21) -
          0.036 * s(mj - 2 * ms) +
          0.022 * c(mj - ms) +
          0.023 * s(2 * mj - 3 * ms + 52) -
          0.016 * s(mj - 5 * ms - 69);
    } else {
      lon += 0.812 * s(2 * mj - 5 * ms - 67.6) -
          0.229 * c(2 * mj - 4 * ms - 2) +
          0.119 * s(mj - 2 * ms - 3) +
          0.046 * s(2 * mj - 6 * ms - 69) +
          0.014 * s(mj - 3 * ms + 32);
      lat += -0.020 * c(2 * mj - 4 * ms - 2) + 0.018 * s(2 * mj - 6 * ms - 49);
    }
    final lo = _rad(lon), la = _rad(lat);
    x = r * cos(lo) * cos(la);
    y = r * sin(lo) * cos(la);
    z = r * sin(la);
  }
  return [x, y, z];
}

/// Bildpunkt eines Planeten zum Zeitpunkt [utc].
GeographicalPosition calculateGeographicalPosition(DateTime utc, Planet planet) {
  final jd = _julianDate(utc);
  final d = jd - 2451543.5;
  final body = planet.name;

  final sun = _heliocentric('sun', d); // geozentrische Sonne

  // geozentrische Planetenposition mit Lichtlaufzeit (2 Iterationen)
  var tau = 0.0;
  late List<double> g;
  late double dist;
  for (var k = 0; k < 3; k++) {
    final p = _heliocentric(body, d - tau);
    g = [p[0] + sun[0], p[1] + sun[1], p[2] + sun[2]];
    dist = sqrt(g[0] * g[0] + g[1] * g[1] + g[2] * g[2]);
    tau = 0.0057755183 * dist; // Lichtlaufzeit in Tagen
  }

  // ekliptikal -> äquatorial
  final eps = _rad(23.4393 - 3.563e-7 * d);
  final xe = g[0];
  final ye = g[1] * cos(eps) - g[2] * sin(eps);
  final ze = g[1] * sin(eps) + g[2] * cos(eps);
  final ra = _norm360(_deg(atan2(ye, xe)));
  final dec = _deg(atan2(ze, sqrt(xe * xe + ye * ye)));

  // Sternzeit Greenwich (mittlere), GHA = GMST − RA
  final t = (jd - 2451545.0) / 36525.0;
  final gmst = _norm360(280.46061837 +
      360.98564736629 * (jd - 2451545.0) +
      0.000387933 * t * t -
      t * t * t / 38710000.0);
  final gha = _norm360(gmst - ra);

  // Horizontalparallaxe: 8,794″ / Entfernung
  final hp = 8.794 / dist / 60.0;

  return GeographicalPosition(
    rightAscension: ra,
    declination: dec,
    gha: gha,
    distance: dist,
    horizontalParallax: hp,
  );
}

// ---------------------------------------------------------------------------
// Höhendifferenzverfahren

/// [utc]             Beobachtungszeitpunkt (UTC)
/// [planet]          beobachteter Planet
/// [assumedPosition] gegißter Ort
/// [sextantAltitude] Sextantenhöhe Hs in Grad
/// [eyeHeight]       Augenhöhe in Metern
/// optional: Indexberichtigung (′, wird addiert), Temperatur, Luftdruck,
///           halbe Länge der ausgegebenen Standlinie in sm
HeightDifferenceResult calculateHeightDifference({
  required DateTime utc,
  required Planet planet,
  required LatLng assumedPosition,
  required double sextantAltitude,
  required double eyeHeight,
  double indexCorrection = 0.0,
  double temperatureC = 10.0,
  double pressureHPa = 1010.0,
  double lopHalfLength = 10.0,
}) {
  final gp = calculateGeographicalPosition(utc, planet);

  // 1. Beschickung
  final dip = eyeHeight > 0 ? 1.76 * sqrt(eyeHeight) : 0.0;
  final ha = sextantAltitude + (indexCorrection - dip) / 60.0;
  final r0 = 1.0 / tan(_rad(ha + 7.31 / (ha + 4.4))); // Bennett
  final refraction =
      r0 * (pressureHPa / 1010.0) * (283.0 / (273.0 + temperatureC));
  final parallax = gp.horizontalParallax * cos(_rad(ha));
  final ho = ha + (parallax - refraction) / 60.0;

  // 2. Hc und Azimut am gegißten Ort
  final phi = _rad(assumedPosition.latitude);
  final dec = _rad(gp.declination);
  final lha = _norm360(gp.gha + assumedPosition.longitude);
  final t = _rad(lha);

  final sinHc = sin(phi) * sin(dec) + cos(phi) * cos(dec) * cos(t);
  final hc = _deg(asin(sinHc.clamp(-1.0, 1.0)));
  final zn = _norm360(_deg(atan2(
    -sin(t) * cos(dec),
    cos(phi) * sin(dec) - sin(phi) * cos(dec) * cos(t),
  )));

  // 3. Höhendifferenz und Standlinie
  final intercept = (ho - hc) * 60.0;
  final ip = _destination(assumedPosition, zn, intercept);
  final p1 = _destination(ip, _norm360(zn + 90), lopHalfLength);
  final p2 = _destination(ip, _norm360(zn - 90), lopHalfLength);

  return HeightDifferenceResult(
    geographicalPosition: gp,
    dip: dip,
    refraction: refraction,
    parallax: parallax,
    observedAltitude: ho,
    computedAltitude: hc,
    localHourAngle: lha,
    azimuth: zn,
    intercept: intercept,
    interceptPoint: ip,
    lopPoint1: p1,
    lopPoint2: p2,
  );
}