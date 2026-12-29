/// Sonne, Mond und Zeit nach der „Astronomy Engine“ von Don Cross (MIT).
///
/// Gekürzte Fassung der Dart-Portierung aus der alten App: Sie rechnet nur mit
/// Sonne, Mond und Erde. Winkel stehen in Grad, Abstände in Astronomischen
/// Einheiten, wo nichts anderes steht.
library;

import 'dart:math';

import '../../src/coordinate.dart';

part 'astronomy_data.dart';

const kilometersPerAu = 1.4959787069098932e+8;
const sunRadius = 695700.0;
const moonMeanRadius = 1737.4;
const _moonEquatorialRadius = 1738.1;
const _moonPolarRadius = 1736.0;
const _earthRadiusKm = 6378.1366;
const _earthFlattening = 0.996647180302104;

/// Lichtgeschwindigkeit in Astronomischen Einheiten je Tag.
const _lightSpeed = 173.1446326846693;
const _solarDaysPerSiderealDay = 0.9972695717592592;
const _daysPerYear = 365.256;
const _synodicMonth = 29.530588;
const _arcsecond = 4.848136811095359935899141e-6;
const _secondsPerDay = 86400.0;

/// Um so viel hebt die Lufthülle ein Gestirn am Horizont an.
const _refractionAtHorizon = 34.0 / 60.0;

typedef _Vector = (double x, double y, double z);
typedef _Matrix = (_Vector, _Vector, _Vector);

enum SkyBody { sun, moon }

/// Zeitpunkt in Tagen seit J2000.0, dem 1. Januar 2000, 12 Uhr.
final class AstroTime {
  /// Weltzeit, für alles, was von der Drehung der Erde abhängt.
  final double ut;

  /// Terrestrische Zeit, die gleichmäßig läuft.
  final double tt;

  AstroTime(this.ut) : tt = ut + _deltaT(ut) / _secondsPerDay;

  AstroTime.of(DateTime utc)
    : this((utc.millisecondsSinceEpoch - 946728000000) / 1000 / _secondsPerDay);

  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(
    ((ut + 10957.5) * _secondsPerDay * 1000).round(),
    isUtc: true,
  );

  AstroTime plus(double days) => AstroTime(ut + days);

  /// TT − UT in Sekunden.
  double get deltaT => _deltaT(ut);

  double get julianCenturies => tt / 36525;
  double get julianMillennia => tt / 365250;

  /// Nutation in Länge und Schiefe, in Bogensekunden.
  late final ({double psi, double eps}) _nutation = _nutationAt(
    julianCenturies,
  );

  double get _meanObliquity {
    final t = julianCenturies;
    final seconds =
        ((((-0.0000000434 * t - 0.000000576) * t + 0.00200340) * t -
                        0.0001831) *
                    t -
                46.836769) *
            t +
        84381.406;
    return seconds / 3600;
  }

  double get _trueObliquity => _meanObliquity + _nutation.eps / 3600;

  /// Wahre Sternzeit in Greenwich, in Stunden.
  late final double siderealTime = () {
    final t = julianCenturies;
    final equinoxes = _nutation.psi * _cosDeg(_meanObliquity);
    final turn = 0.7790572732640 + 0.00273781191135448 * ut;
    final rotation = 360.0 * ((turn + ut.remainder(1)) % 1);
    final seconds =
        equinoxes +
        0.014506 +
        ((((-0.0000000368 * t - 0.000029956) * t - 0.00000044) * t +
                        1.3915817) *
                    t +
                4612.156534) *
            t;
    return ((seconds / 3600 + rotation) % 360) / 15;
  }();
}

/// Näherung für TT − UT in Sekunden nach Espenak und Meeus.
double _deltaT(double ut) {
  final y = 2000 + (ut - 14) / 365.24217;
  double polynomial(double u, List<double> factors) =>
      factors.reversed.fold(0, (sum, factor) => sum * u + factor);
  final century = (y - 1820) / 100;
  final distant = -20 + 32 * century * century;
  return switch (y) {
    < -500 => distant,
    < 500 => polynomial(y / 100, const [
      10583.6,
      -1014.41,
      33.78311,
      -5.952053,
      -0.1798452,
      0.022174192,
      0.0090316521,
    ]),
    < 1600 => polynomial((y - 1000) / 100, const [
      1574.2,
      -556.01,
      71.23472,
      0.319781,
      -0.8503463,
      -0.005050998,
      0.0083572073,
    ]),
    < 1700 => polynomial(y - 1600, const [120, -0.9808, -0.01532, 1 / 7129]),
    < 1800 => polynomial(y - 1700, const [
      8.83,
      0.1603,
      -0.0059285,
      0.00013336,
      -1 / 1174000,
    ]),
    < 1860 => polynomial(y - 1800, const [
      13.72,
      -0.332447,
      0.0068612,
      0.0041116,
      -0.00037436,
      0.0000121272,
      -0.0000001699,
      0.000000000875,
    ]),
    < 1900 => polynomial(y - 1860, const [
      7.62,
      0.5737,
      -0.251754,
      0.01680668,
      -0.0004473624,
      1 / 233174,
    ]),
    < 1920 => polynomial(y - 1900, const [
      -2.79,
      1.494119,
      -0.0598939,
      0.0061966,
      -0.000197,
    ]),
    < 1941 => polynomial(y - 1920, const [
      21.20,
      0.84493,
      -0.076100,
      0.0020936,
    ]),
    < 1961 => polynomial(y - 1950, const [29.07, 0.407, -1 / 233, 1 / 2547]),
    < 1986 => polynomial(y - 1975, const [45.45, 1.067, -1 / 260, -1 / 718]),
    < 2005 => polynomial(y - 2000, const [
      63.86,
      0.3345,
      -0.060374,
      0.0017275,
      0.000651814,
      0.00002373599,
    ]),
    < 2050 => polynomial(y - 2000, const [62.92, 0.32217, 0.005589]),
    < 2150 => distant - 0.5628 * (2150 - y),
    _ => distant,
  };
}

/// Die fünf größten Glieder der Reihe IAU 2000B.
({double psi, double eps}) _nutationAt(double t) {
  double angle(double start, double speed) =>
      (start + t * speed).remainder(1296000) * _arcsecond;
  final sunAnomaly = angle(1287104.79305, 129596581.0481);
  final f = angle(335779.526232, 1739527262.8478);
  final d = angle(1072260.70369, 1602961601.2090);
  final node = angle(450160.398036, -6962890.5431);

  var psi = 0.0, eps = 0.0;
  void add(double angle, _Vector longitude, _Vector obliquity) {
    final s = sin(angle), c = cos(angle);
    psi += (longitude.$1 + longitude.$2 * t) * s + longitude.$3 * c;
    eps += (obliquity.$1 + obliquity.$2 * t) * c + obliquity.$3 * s;
  }

  add(node, (-172064161, -174666, 33386), (92052331, 9086, 15377));
  add(2 * (f - d + node), (-13170906, -1675, -13696), (5730336, -3015, -4587));
  add(2 * (f + node), (-2276413, -234, 2796), (978459, -485, 1374));
  add(2 * node, (2074554, 207, -698), (-897492, 470, -291));
  add(sunAnomaly, (1475877, -3633, 11817), (73871, -184, -1924));
  return (psi: -0.000135 + psi * 1e-7, eps: 0.000388 + eps * 1e-7);
}

// Drehungen

/// Von J2000 zum mittleren Äquator des Tages.
_Matrix _precession(AstroTime time) {
  final t = time.julianCenturies;
  double angle(List<double> factors) =>
      factors.reversed.fold<double>(0, (sum, factor) => sum * t + factor) *
      _arcsecond;
  const eps0 = 84381.406;
  final psi = angle(const [
    0,
    5038.481507,
    -1.0790069,
    -0.00114045,
    0.000132851,
    -0.0000000951,
  ]);
  final omega = angle(const [
    eps0,
    -0.025754,
    0.0512623,
    -0.00772503,
    -0.000000467,
    0.0000003337,
  ]);
  final chi = angle(const [
    0,
    10.556403,
    -2.3814292,
    -0.00121197,
    0.000170663,
    -0.0000000560,
  ]);
  final sa = sin(eps0 * _arcsecond), ca = cos(eps0 * _arcsecond);
  final sb = sin(-psi), cb = cos(-psi);
  final sc = sin(-omega), cc = cos(-omega);
  final sd = sin(chi), cd = cos(chi);
  return (
    (
      cd * cb - sb * sd * cc,
      cd * sb * ca + sd * cc * cb * ca - sa * sd * sc,
      cd * sb * sa + sd * cc * cb * sa + ca * sd * sc,
    ),
    (
      -sd * cb - sb * cd * cc,
      -sd * sb * ca + cd * cc * cb * ca - sa * cd * sc,
      -sd * sb * sa + cd * cc * cb * sa + ca * cd * sc,
    ),
    (sb * sc, -sc * cb * ca - sa * cc, -sc * cb * sa + cc * ca),
  );
}

/// Vom mittleren zum wahren Äquator des Tages.
_Matrix _nutationMatrix(AstroTime time) {
  final mean = degToRadian(time._meanObliquity);
  final obliquity = degToRadian(time._trueObliquity);
  final psi = time._nutation.psi * _arcsecond;
  final cm = cos(mean), sm = sin(mean);
  final ct = cos(obliquity), st = sin(obliquity);
  final cp = cos(psi), sp = sin(psi);
  return (
    (cp, -sp * cm, -sp * sm),
    (sp * ct, cp * cm * ct + sm * st, cp * sm * ct - cm * st),
    (sp * st, cp * cm * st - sm * ct, cp * sm * st + cm * ct),
  );
}

double _dot(_Vector a, _Vector b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;

double _length(_Vector v) => sqrt(_dot(v, v));

_Vector _plus(_Vector a, _Vector b, [double factor = 1]) =>
    (a.$1 + b.$1 * factor, a.$2 + b.$2 * factor, a.$3 + b.$3 * factor);

_Vector _rotate(_Matrix m, _Vector v) =>
    (_dot(m.$1, v), _dot(m.$2, v), _dot(m.$3, v));

_Vector _rotateBack(_Matrix m, _Vector v) => (
  m.$1.$1 * v.$1 + m.$2.$1 * v.$2 + m.$3.$1 * v.$3,
  m.$1.$2 * v.$1 + m.$2.$2 * v.$2 + m.$3.$2 * v.$3,
  m.$1.$3 * v.$1 + m.$2.$3 * v.$2 + m.$3.$3 * v.$3,
);

/// Vom Äquator J2000 zum wahren Äquator des Tages.
_Vector _toDate(_Vector v, AstroTime time) =>
    _rotate(_nutationMatrix(time), _rotate(_precession(time), v));

/// Dreht um die x-Achse, die zum Frühlingspunkt zeigt: vom Äquator zur Ekliptik,
/// mit negativer Schiefe zurück.
_Vector _tilt(_Vector v, double obliquity) {
  final c = _cosDeg(obliquity), s = _sinDeg(obliquity);
  return (v.$1, v.$2 * c + v.$3 * s, -v.$2 * s + v.$3 * c);
}

double _sinDeg(double angle) => sin(degToRadian(angle));
double _cosDeg(double angle) => cos(degToRadian(angle));

/// Länge und Breite einer Richtung in Grad.
({double longitude, double latitude}) _direction(_Vector v) => (
  longitude: radianToDeg(atan2(v.$2, v.$1)) % 360,
  latitude: radianToDeg(atan2(v.$3, sqrt(v.$1 * v.$1 + v.$2 * v.$2))),
);

_Vector _fromSphere(double longitude, double latitude, double radius) => (
  radius * cos(latitude) * cos(longitude),
  radius * cos(latitude) * sin(longitude),
  radius * sin(latitude),
);

// Orte von Erde, Sonne und Mond

double _sumSeries(_Series series, double t) {
  var sum = 0.0, power = 1.0;
  for (final terms in series) {
    var part = 0.0;
    for (final (amplitude, phase, frequency) in terms) {
      part += amplitude * cos(phase + t * frequency);
    }
    sum += power * part;
    power *= t;
  }
  return sum;
}

/// Von der Sonne zur Erde, Äquator J2000.
_Vector _earth(AstroTime time) {
  final t = time.julianMillennia;
  final (x, y, z) = _fromSphere(
    _sumSeries(_earthLongitude, t),
    _sumSeries(_earthLatitude, t),
    _sumSeries(_earthRadius, t),
  );
  return (
    x + 0.000000440360 * y - 0.000000190919 * z,
    -0.000000479966 * x + 0.917482137087 * y - 0.397776982902 * z,
    0.397776982902 * y + 0.917482137087 * z,
  );
}

double _earthDistance(AstroTime time) =>
    _sumSeries(_earthRadius, time.julianMillennia);

/// Vom Erdmittelpunkt zur Sonne, wie das Licht jetzt ankommt.
_Vector _sun(AstroTime time) {
  var sent = time;
  for (var i = 0; i < 10; i++) {
    final next = time.plus(-_earthDistance(sent) / _lightSpeed);
    final done = (next.tt - sent.tt).abs() < 1e-9;
    if (done) break;
    sent = next;
  }
  final (x, y, z) = _earth(sent);
  return (-x, -y, -z);
}

/// Mond, bezogen auf die mittlere Ekliptik des Tages: Winkel in Radiant.
({double longitude, double latitude, double distance}) _moonOrbit(
  AstroTime time,
) {
  final t = time.julianCenturies;
  const arc = 3600 * 180 / pi;
  double sine(double turns) => sin(2 * pi * turns);
  double angle(double start, double speed, double bend, double extra) {
    final turns = start + speed * t + bend * t * t;
    return 2 * pi * (turns - turns.floorToDouble()) + extra / arc;
  }

  final s1 = sine(0.19833 + 0.05611 * t), s2 = sine(0.27869 + 0.04508 * t);
  final s3 = sine(0.16827 - 0.36903 * t), s4 = sine(0.34734 - 5.37261 * t);
  final s5 = sine(0.10498 - 5.37899 * t), s6 = sine(0.42681 - 0.41855 * t);
  final s7 = sine(0.14943 - 5.37511 * t);
  final dl0 =
      0.84 * s1 + 0.31 * s2 + 14.27 * s3 + 7.26 * s4 + 0.28 * s5 + 0.24 * s6;
  final dl =
      2.94 * s1 + 0.31 * s2 + 14.27 * s3 + 9.34 * s4 + 1.12 * s5 + 0.83 * s6;
  final dls = -6.40 * s1 - 1.89 * s6;
  final df =
      0.21 * s1 +
      0.31 * s2 +
      14.27 * s3 -
      88.70 * s4 -
      15.30 * s5 +
      0.24 * s6 -
      1.86 * s7;
  final dgam =
      -3332.0e-9 * sine(0.59734 - 5.37261 * t) -
      539.0e-9 * sine(0.35498 - 5.37899 * t) -
      64.0e-9 * sine(0.39943 - 5.37511 * t);

  final l0 = angle(0.60643382, 1336.85522467, -0.00000313, dl0);
  // Mittlere Anomalie von Mond und Sonne, Abstand vom Knoten, Elongation; dazu
  // je ein Faktor.
  final f = angle(0.25909118, 1342.22782980, -0.00000892, df);
  final angles = [
    (angle(0.37489701, 1325.55240982, 0.00002565, dl), 1.000002208),
    (
      angle(0.99312619, 99.99735956, -0.00000044, dls),
      0.997504612 - 0.002495388 * t,
    ),
    (f, 1.000002708 + 139.978 * dgam),
    (angle(0.82736186, 1236.85308708, -0.00000397, dl0 - dls), 1.0),
  ];

  ({double c, double s}) term(int p, int q, int r, int d) {
    var size = 1.0, sum = 0.0;
    for (final (i, n) in [p, q, r, d].indexed) {
      final (angle, factor) = angles[i];
      size *= pow(factor, n.abs());
      sum += n * angle;
    }
    return (c: size * cos(sum), s: size * sin(sum));
  }

  var longitude = 0.0, ds = 0.0, gamma = 0.0, parallax = 3422.7;
  for (final (l, s, g, p, n1, n2, n3, n4) in _moonTerms) {
    final wave = term(n1, n2, n3, n4);
    longitude += l * wave.s;
    ds += s * wave.s;
    gamma += g * wave.c;
    parallax += p * wave.c;
  }
  var n = 0.0;
  for (final (factor, n1, n2, n3, n4) in const [
    (-526.069, 0, 0, 1, -2),
    (-3.352, 0, 0, 1, -4),
    (44.297, 1, 0, 1, -2),
    (-6.000, 1, 0, 1, -4),
    (20.599, -1, 0, 1, 0),
    (-30.598, -1, 0, 1, -2),
    (-24.649, -2, 0, 1, 0),
    (-2.000, -2, 0, 1, -2),
    (-22.571, 0, 1, 1, -2),
    (10.985, 0, -1, 1, -2),
  ]) {
    n += factor * term(n1, n2, n3, n4).s;
  }
  // Störungen durch die Planeten.
  for (final (factor, start, speed) in const [
    (0.82, 0.7736, -62.5512),
    (0.31, 0.0466, -125.1025),
    (0.35, 0.5785, -25.1042),
    (0.66, 0.4591, 1335.8075),
    (0.64, 0.3130, -91.5680),
    (1.14, 0.1480, 1331.2898),
    (0.21, 0.5918, 1056.5859),
    (0.44, 0.5784, 1322.8595),
    (0.24, 0.2275, -5.7374),
    (0.28, 0.2965, 2.6929),
    (0.33, 0.3132, 6.3368),
  ]) {
    longitude += factor * sine(start + speed * t);
  }

  final s = f + ds / arc;
  final latitude =
      (1.000002708 + 139.978 * dgam) * (18518.511 + 1.189 + gamma) * sin(s) -
      6.24 * sin(3 * s) +
      n;
  return (
    longitude: (l0 + longitude / arc) % (2 * pi),
    latitude: latitude / arc,
    distance: arc * _earthRadiusKm / kilometersPerAu / (0.999953253 * parallax),
  );
}

/// Vom Erdmittelpunkt zum Mond, mittlerer Äquator des Tages.
_Vector _moonOfDate(AstroTime time) {
  final (:longitude, :latitude, :distance) = _moonOrbit(time);
  return _tilt(
    _fromSphere(longitude, latitude, distance),
    -time._meanObliquity,
  );
}

/// Vom Erdmittelpunkt zum Gestirn, Äquator J2000.
_Vector _fromEarth(SkyBody body, AstroTime time) => switch (body) {
  SkyBody.sun => _sun(time),
  SkyBody.moon => _rotateBack(_precession(time), _moonOfDate(time)),
};

/// Vom Erdmittelpunkt zum Ort auf der Erde, wahrer Äquator des Tages.
_Vector _observer(Coordinate place, AstroTime time) {
  final latitude = degToRadian(place.latitude);
  final s = sin(latitude), c = cos(latitude);
  final factor =
      _earthRadiusKm /
      kilometersPerAu /
      sqrt(c * c + _earthFlattening * _earthFlattening * s * s);
  final angle = degToRadian(15 * time.siderealTime + place.longitude);
  return (
    factor * c * cos(angle),
    factor * c * sin(angle),
    factor * _earthFlattening * _earthFlattening * s,
  );
}

/// Vom Ort auf der Erde zum Gestirn, wahrer Äquator des Tages.
_Vector _seenFrom(Coordinate place, SkyBody body, AstroTime time) =>
    _plus(_toDate(_fromEarth(body, time), time), _observer(place, time), -1);

/// Richtung über dem Horizont, ohne Lufthülle.
({double azimuth, double altitude}) _horizontal(
  _Vector body,
  Coordinate place,
  AstroTime time,
) {
  final angle = 15 * time.siderealTime + place.longitude;
  final sl = _sinDeg(place.latitude), cl = _cosDeg(place.latitude);
  final sa = _sinDeg(angle), ca = _cosDeg(angle);
  final up = _dot(body, (cl * ca, cl * sa, sl));
  final north = _dot(body, (-sl * ca, -sl * sa, cl));
  final east = _dot(body, (-sa, ca, 0));
  return (
    azimuth: radianToDeg(atan2(east, north)) % 360,
    altitude: radianToDeg(atan2(up, sqrt(north * north + east * east))),
  );
}

/// So viel höher steht ein Gestirn durch die Lufthülle (nach Saemundsson).
double _refraction(double altitude) {
  final h = max(altitude, -1.0);
  final lift = 1.02 / tan(degToRadian(h + 10.3 / (h + 5.11))) / 60;
  // Weit unter dem Horizont läuft sie auf null aus.
  return altitude < -1 ? lift * (altitude + 90) / 89 : lift;
}

/// Stand eines Gestirns an einem Ort.
final class SkyPosition {
  final SkyBody body;
  final Coordinate place;
  final AstroTime time;

  SkyPosition(this.body, this.place, this.time);

  late final _Vector _center = _fromEarth(body, time);

  late final _Vector _seen = _plus(
    _toDate(_center, time),
    _observer(place, time),
    -1,
  );

  late final ({double azimuth, double altitude}) _horizon = _horizontal(
    _seen,
    place,
    time,
  );

  /// Himmelsrichtung, 0 ist Norden.
  double get azimuth => _horizon.azimuth;

  /// Höhe über dem Horizont, samt Lufthülle.
  double get altitude => _horizon.altitude + _refraction(_horizon.altitude);

  late final ({double longitude, double latitude}) _equator = _direction(
    _rotateBack(_precession(time), _rotateBack(_nutationMatrix(time), _seen)),
  );

  /// Rektaszension in Stunden, Äquator J2000.
  double get rightAscension => _equator.longitude / 15;
  double get declination => _equator.latitude;

  late final ({double longitude, double latitude}) _ecliptic = _direction(
    _tilt(switch (body) {
      // Ohne die Laufzeit des Lichts, wie in der alten App.
      SkyBody.sun => _toDate(_plus((0, 0, 0), _earth(time), -1), time),
      SkyBody.moon => _rotate(_nutationMatrix(time), _moonOfDate(time)),
    }, time._trueObliquity),
  );

  double get eclipticLongitude => _ecliptic.longitude;
  double get eclipticLatitude => _ecliptic.latitude;

  /// Abstände in Kilometern, von Mittelpunkt zu Mittelpunkt und vom Ort aus zum
  /// Mittelpunkt und zur Oberfläche.
  double get distanceFromEarthCenter => _length(_center) * kilometersPerAu;
  double get distance => _length(_seen) * kilometersPerAu;
  double get distanceToSurface =>
      distance -
      switch (body) {
        SkyBody.sun => sunRadius,
        SkyBody.moon => _moonRadiusTowardsEarth(time),
      };

  /// Scheinbarer Durchmesser in Grad.
  double get diameter =>
      2 *
      radianToDeg(
        atan(
          switch (body) {
                SkyBody.sun => sunRadius,
                SkyBody.moon => moonMeanRadius,
              } /
              distance,
        ),
      );
}

/// Phase des Mondes: 0 ist Neumond, 180 Vollmond.
double moonPhaseAngle(AstroTime time) {
  double longitude(_Vector v) =>
      _direction(_tilt(_toDate(v, time), time._trueObliquity)).longitude;
  final sun = _plus((0, 0, 0), _earth(time), -1);
  return (longitude(_fromEarth(SkyBody.moon, time)) - longitude(sun)) % 360;
}

/// Alter des Mondes in Tagen seit Neumond.
double moonAge(AstroTime time) => moonPhaseAngle(time) / 360 * _synodicMonth;

/// Beleuchteter Anteil der Mondscheibe, 0 bis 1.
double moonIllumination(AstroTime time) {
  final moon = _fromEarth(SkyBody.moon, time);
  final fromSun = _plus(_earth(time), moon);
  return (1 + _dot(moon, fromSun) / _length(moon) / _length(fromSun)) / 2;
}

/// Der Mond ist abgeplattet; es zählt, wie weit er sich gerade neigt.
double _moonRadiusTowardsEarth(AstroTime time) {
  final tilt = _moonLibration(time);
  const a = _moonEquatorialRadius, b = _moonPolarRadius;
  final s = sin(tilt), c = cos(tilt);
  return a * b / sqrt(a * a * s * s + b * b * c * c);
}

/// Libration in der Breite, in Radiant.
double _moonLibration(AstroTime time) {
  final t = time.julianCenturies;
  final t2 = t * t, t3 = t2 * t, t4 = t2 * t2;
  final (:longitude, :latitude, distance: _) = _moonOrbit(time);
  const cosTilt = 0.99963739787586170, sinTilt = 0.02692717526916351;
  double angle(double degrees) => degToRadian(degrees % 360);
  final f = angle(
    93.2720950 +
        483202.0175233 * t -
        0.0036539 * t2 -
        t3 / 3526000 +
        t4 / 863310000,
  );
  final node = angle(
    125.0445479 -
        1934.1362891 * t +
        0.0020754 * t2 +
        t3 / 467441 -
        t4 / 60616000,
  );
  final m = angle(
    134.9633964 +
        477198.8675055 * t +
        0.0087414 * t2 +
        t3 / 69699 -
        t4 / 14712000,
  );
  final d = angle(
    297.8501921 +
        445267.1114034 * t -
        0.0018819 * t2 +
        t3 / 545868 -
        t4 / 113065000,
  );
  final w = longitude - node;
  final a = atan2(
    sin(w) * cos(latitude) * cosTilt - sin(latitude) * sinTilt,
    cos(w) * cos(latitude),
  );
  final optical = asin(
    -sin(w) * cos(latitude) * sinTilt - sin(latitude) * cosTilt,
  );
  final rho =
      -0.02752 * cos(m) -
      0.02245 * sin(f) +
      0.00684 * cos(m - 2 * f) -
      0.00293 * cos(2 * f) -
      0.00085 * cos(2 * f - 2 * d) -
      0.00054 * cos(m - 2 * d) -
      0.00020 * sin(m + f) -
      0.00020 * cos(m + 2 * f) -
      0.00020 * cos(m - f) +
      0.00014 * cos(m + 2 * f - 2 * d);
  final sigma =
      -0.02816 * sin(m) +
      0.02244 * cos(f) -
      0.00682 * sin(m - 2 * f) -
      0.00279 * sin(2 * f) -
      0.00083 * sin(2 * f - 2 * d) +
      0.00069 * sin(m - 2 * d) +
      0.00040 * cos(m + f) -
      0.00025 * sin(2 * m) -
      0.00023 * sin(m + 2 * f) +
      0.00020 * cos(m - f) +
      0.00019 * sin(m - f) +
      0.00013 * sin(m + 2 * f - 2 * d) -
      0.00010 * cos(m - 3 * f);
  return optical + degToRadian(sigma * cos(a) - rho * sin(a));
}

// Zeitpunkte suchen

/// Nullstelle von [f] zwischen [from] und [to], wo [f] das Vorzeichen wechselt.
AstroTime _root(
  AstroTime from,
  AstroTime to,
  double toleranceSeconds,
  double Function(AstroTime) f,
) {
  // Verfahren von Illinois: Sekanten, die beide Grenzen nachziehen.
  var a = from.ut, b = to.ut;
  var fa = f(from), fb = f(to);
  final tolerance = toleranceSeconds / _secondsPerDay;
  var side = 0;
  for (var i = 0; i < 100 && (b - a).abs() > tolerance; i++) {
    if (fa == 0) return AstroTime(a);
    final middle = i % 8 == 7 ? (a + b) / 2 : (a * fb - b * fa) / (fb - fa);
    final time = AstroTime(middle);
    final value = f(time);
    if (value == 0) return time;
    if ((value < 0) == (fa < 0)) {
      if (middle - a < tolerance / 10 && side == -1) return time;
      a = middle;
      fa = value;
      if (side == -1) fb /= 2;
      side = -1;
    } else {
      if (b - middle < tolerance / 10 && side == 1) return time;
      b = middle;
      fb = value;
      if (side == 1) fa /= 2;
      side = 1;
    }
  }
  return AstroTime((a + b) / 2);
}

/// Alle Zeitpunkte ab [start] und vor [end], zu denen der obere Rand (Aufgang)
/// oder mit [altitude] der Mittelpunkt diese Höhe überschreitet, mit [rising] =
/// `false` unterschreitet.
List<AstroTime> crossings(
  SkyBody body,
  Coordinate place,
  AstroTime start,
  AstroTime end, {
  required bool rising,
  double? altitude,
}) {
  final target = altitude ?? -_refractionAtHorizon;
  final radius = switch (body) {
    _ when altitude != null => 0.0,
    SkyBody.sun => sunRadius,
    SkyBody.moon => _moonEquatorialRadius,
  };
  double height(AstroTime time) {
    final seen = _seenFrom(place, body, time);
    final edge = radianToDeg(asin(radius / kilometersPerAu / _length(seen)));
    final value = _horizontal(seen, place, time).altitude + edge - target;
    return rising ? value : -value;
  }

  // So schnell ändert sich die Höhe höchstens, in Grad je Tag.
  final (turn, drift) = switch (body) {
    SkyBody.sun => (0.8, 0.5),
    SkyBody.moon => (4.5, 8.2),
  };
  final speed =
      (360 / _solarDaysPerSiderealDay - turn) * _cosDeg(place.latitude).abs() +
      drift * _sinDeg(place.latitude).abs();

  final found = <AstroTime>[];
  void search(AstroTime t1, AstroTime t2, double h1, double h2) {
    if (h1 < 0 && h2 >= 0) {
      found.add(_root(t1, t2, 0.1, height));
      return;
    }
    if (h1 >= 0 && h2 < 0) return;
    // Beide auf derselben Seite: Dazwischen kann ein kurzer Bogen liegen, nahe
    // den Polen auch nur wenige Minuten lang.
    final days = t2.ut - t1.ut;
    if (days * _secondsPerDay < 1) return;
    if (min(h1.abs(), h2.abs()) > speed * days / 2) return;
    final middle = AstroTime((t1.ut + t2.ut) / 2);
    final h = height(middle);
    search(t1, middle, h1, h);
    search(middle, t2, h, h2);
  }

  // Kleine Schritte: Nahe den Polen geht der Mond manchmal zweimal kurz
  // hintereinander auf oder unter.
  var from = start, heightFrom = height(start);
  while (from.ut < end.ut) {
    final to = AstroTime(min(from.ut + 0.05, end.ut));
    final heightTo = height(to);
    search(from, to, heightFrom, heightTo);
    from = to;
    heightFrom = heightTo;
  }
  return found;
}

/// Höchststand: der erste Durchgang durch die Mitte des Himmels ab [start].
AstroTime nextCulmination(SkyBody body, Coordinate place, AstroTime start) {
  var time = start;
  for (var i = 0; i < 50; i++) {
    final star = _direction(_seenFrom(place, body, time)).longitude / 15;
    var hours = (star - place.longitude / 15 - time.siderealTime) % 24;
    // Beim ersten Mal nach vorn suchen, danach den kürzesten Weg.
    if (i > 0 && hours > 12) hours -= 24;
    if (hours.abs() * 3600 < 0.1) break;
    time = time.plus(hours / 24 * _solarDaysPerSiderealDay);
  }
  return time;
}

/// Beginn der Jahreszeit: Die Sonne erreicht die ekliptikale Länge
/// [quarter] · 90°, gezählt ab der Tagundnachtgleiche im März.
AstroTime seasonStart(int year, int quarter) {
  double offset(AstroTime time) {
    final sent = time.plus(-1 / _lightSpeed);
    final sun = _plus((0, 0, 0), _earth(sent), -1);
    final longitude = _direction(_tilt(_toDate(sun, sent), sent._trueObliquity))
        .longitude;
    return (longitude - quarter * 90 + 180) % 360 - 180;
  }

  final start = AstroTime.of(DateTime.utc(year, 3 + 3 * quarter, 10));
  return _root(start, start.plus(20), 0.01, offset);
}

/// Sonnennächster und sonnenfernster Punkt der Erdbahn: der jeweils erste ab
/// Anfang des Jahres, mit dem Abstand in Astronomischen Einheiten.
({AstroTime time, double distance}) earthApsis(
  int year, {
  required bool nearest,
}) {
  double slope(AstroTime time) {
    const step = 0.001;
    final change =
        _earthDistance(time.plus(step / 2)) -
        _earthDistance(time.plus(-step / 2));
    return nearest ? change : -change;
  }

  var from = AstroTime.of(DateTime.utc(year));
  var slopeFrom = slope(from);
  while (true) {
    final to = from.plus(_daysPerYear / 6);
    final slopeTo = slope(to);
    if (slopeFrom < 0 && slopeTo >= 0) {
      final time = _root(from, to, 1, slope);
      return (time: time, distance: _earthDistance(time));
    }
    from = to;
    slopeFrom = slopeTo;
  }
}
