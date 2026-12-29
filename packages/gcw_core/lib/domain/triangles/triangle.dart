/// Besondere Punkte und Kreise von Dreiecken aus Geodäten (ARC-027).
library;

import 'dart:math';

import '../coordinates/center.dart';
import '../coordinates/geodesy.dart';
import '../coordinates/geographic_lib.dart';
import '../coordinates/intersections.dart';
import '../coordinates/segments.dart';

/// Kreis, der alle drei Seiten oder ihre Verlängerungen berührt. [touchpoints]
/// liegen auf AB, BC und CA.
typedef TouchingCircle = ({
  Coordinate center,
  double radius,
  List<Coordinate> touchpoints,
});

/// Schnittpunkt dreier Linien. Auf dem Ellipsoid treffen sie sich nicht genau:
/// [deviation] ist der mittlere Abstand der drei Schnittpunkte zur Mitte.
typedef SpecialPoint = ({
  Coordinate point,
  double deviation,
  List<(Coordinate, Coordinate)> lines,
});

final class EllipsoidTriangle {
  final Coordinate a, b, c;
  final Ellipsoid ellipsoid;

  /// Fläche in Quadratmetern, negativ im Uhrzeigersinn.
  final double _area;

  EllipsoidTriangle(this.a, this.b, this.c, this.ellipsoid)
    : _area = polygonArea([a, b, c], ellipsoid);

  List<Coordinate> get corners => [a, b, c];

  double get area => _area.abs();

  /// Falsch bei gleichen Punkten und bei Punkten auf einer Linie.
  bool get isValid {
    if (equalsCoordinate(a, b) ||
        equalsCoordinate(b, c) ||
        equalsCoordinate(c, a)) {
      return false;
    }
    final [short, middle, long] = _lengths..sort();
    return short + middle - long >= 1e-3 && area >= 1e-3;
  }

  /// Vorzeichen des Abstands innen: Im Uhrzeigersinn liegt das Innere rechts der
  /// Seiten.
  int get insideSign => _area < 0 ? 1 : -1;

  List<double> get _lengths => [
    for (final (from, to) in _sides)
      distanceBearing(from, to, ellipsoid).distance,
  ];

  /// AB, BC und CA.
  List<(Coordinate, Coordinate)> get _sides => [(a, b), (b, c), (c, a)];

  Geodesic _through(Coordinate from, Coordinate to) =>
      (start: from, bearing: distanceBearing(from, to, ellipsoid).bearingAToB);

  /// Mittelpunkte von AB, BC und CA.
  List<Coordinate> get midpoints => [
    for (final (from, to) in _sides)
      segmentLine(from, to, 2, ellipsoid).points.single,
  ];

  /// Schwerpunkt; `null`, wenn sich die Ecken aufheben.
  Coordinate? get centroid => centerOfGravity(corners);

  /// `null`, wenn kein solcher Kreis zu finden ist.
  TouchingCircle? get incircle => _touching(const (1, 1, 1));

  /// Ankreise an BC, CA und AB, also gegenüber von A, B und C.
  List<TouchingCircle?> get excircles => [
    _touching(const (1, -1, 1)),
    _touching(const (1, 1, -1)),
    _touching(const (-1, 1, 1)),
  ];

  /// Der Mittelpunkt liegt von AB, BC und CA gleich weit entfernt, und zwar je
  /// nach [sides] innen (1) oder außen (-1).
  TouchingCircle? _touching((int, int, int) sides) {
    final lines = [for (final (from, to) in _sides) _through(from, to)];
    final inside = insideSign;
    final signs = [sides.$1 * inside, sides.$2 * inside, sides.$3 * inside];
    double distance(Coordinate p, int side) =>
        signs[side] * signedDistance(p, lines[side], ellipsoid);

    final longest = _lengths.reduce(max);
    final start = _onSphere(signs);
    if (start == null) return null;
    final center = solveOnEllipsoid(
      start,
      ellipsoid,
      errors: (p) {
        final ab = distance(p, 0);
        return (ab - distance(p, 1), ab - distance(p, 2));
      },
      reach: (_) => longest,
      goal: 1e-8,
      tolerance: 1e-5,
    );
    // Auch auf der Rückseite der Erde sind die Abstände gleich, dort negativ.
    if (center == null || distance(center, 0) <= 1e-6) return null;
    final touchpoints = [
      for (final line in lines) orthogonalProjection(center, line, ellipsoid),
    ];
    final radii = [
      for (final point in touchpoints)
        distanceBearing(center, point, ellipsoid).distance,
    ];
    return (
      center: center,
      radius: radii.reduce((x, y) => x + y) / 3,
      touchpoints: touchpoints,
    );
  }

  /// Der Mittelpunkt auf einer Kugel: Er hat zu den Achsen der drei Großkreise
  /// denselben Winkel.
  Coordinate? _onSphere(List<int> signs) {
    final [ab, bc, ca] = [
      for (final (i, (from, to)) in _sides.indexed)
        _scaled(_cross(_vector(from), _vector(to)), -signs[i].toDouble()),
    ];
    final axis = _cross(_minus(ab, bc), _minus(bc, ca));
    final length = sqrt(_dot(axis, axis));
    if (length < 1e-9) return null;
    final (x, y, z) = _scaled(axis, _dot(axis, ab) < 0 ? -1 : 1);
    return Coordinate(
      radianToDeg(atan2(z, sqrt(x * x + y * y))),
      radianToDeg(atan2(y, x)),
    );
  }

  /// Schnittpunkt der Höhen.
  SpecialPoint? get orthocenter => _common([
    for (final (corner, from, to) in [(a, b, c), (b, c, a), (c, a, b)])
      (corner, orthogonalProjection(corner, _through(from, to), ellipsoid)),
  ]);

  /// Erster Napoleon-Punkt mit gleichseitigen Dreiecken außen auf den Seiten,
  /// zweiter mit [outer] = `false` nach innen.
  SpecialPoint? napoleon({required bool outer}) {
    final lines = <(Coordinate, Coordinate)>[];
    for (final (corner, from, to) in [(a, b, c), (b, c, a), (c, a, b)]) {
      final radius = distanceBearing(from, to, ellipsoid).distance;
      final tips = intersectCircles(
        (center: from, radius: radius),
        (center: to, radius: radius),
        ellipsoid,
      );
      if (tips == null || tips.length != 2) return null;
      final side = _through(from, to);
      final tip = tips.firstWhere(
        (p) => (signedDistance(p, side, ellipsoid) * insideSign > 0) != outer,
        orElse: () => tips.first,
      );
      final center = centerOfGravity([from, to, tip]);
      if (center == null) return null;
      lines.add((center, corner));
    }
    return _common(lines);
  }

  SpecialPoint? _common(List<(Coordinate, Coordinate)> lines) {
    final points = <Coordinate>[];
    for (final (i, j) in const [(0, 1), (1, 2), (2, 0)]) {
      final (from1, to1) = lines[i];
      final (from2, to2) = lines[j];
      if (equalsCoordinate(from1, to1) || equalsCoordinate(from2, to2)) {
        return null;
      }
      final lineI = _through(from1, to1), lineJ = _through(from2, to2);
      var point = intersectGeodesics(lineI, lineJ, ellipsoid);
      if (point == null) return null;
      // Zwei Linien schneiden sich auf beiden Seiten der Erde: Es zählt die
      // Seite des ersten Schnittpunkts.
      if (points.isNotEmpty && _far(points.first, point)) {
        point = intersectGeodesics(_halfway(lineI), _halfway(lineJ), ellipsoid);
        if (point == null) return null;
      }
      points.add(point);
    }
    final center = centerOfGravity(points);
    if (center == null) return null;
    final distances = [
      for (final point in points)
        distanceBearing(point, center, ellipsoid).distance,
    ];
    final deviation = distances.reduce((x, y) => x + y) / 3;
    // Dann treffen sich die Linien nicht einmal ungefähr.
    if (deviation > 1e6) return null;
    return (point: center, deviation: deviation, lines: lines);
  }

  double get _halfTurn => pi * (ellipsoid.a + ellipsoid.b) / 2;

  bool _far(Coordinate p, Coordinate q) =>
      distanceBearing(p, q, ellipsoid).distance > _halfTurn / 2;

  /// Dieselbe Linie, auf der anderen Seite der Erde begonnen.
  Geodesic _halfway(Geodesic line) {
    final moved = geodeticDirect(
      line.start,
      line.bearing,
      _halfTurn,
      ellipsoid,
    );
    return (
      start: normalizeCoordinate(moved.lat2, moved.lon2),
      bearing: moved.azi2,
    );
  }
}

typedef _Vector = (double, double, double);

_Vector _vector(Coordinate p) {
  final lat = degToRadian(p.latitude), lon = degToRadian(p.longitude);
  return (cos(lat) * cos(lon), cos(lat) * sin(lon), sin(lat));
}

double _dot(_Vector p, _Vector q) => p.$1 * q.$1 + p.$2 * q.$2 + p.$3 * q.$3;

_Vector _minus(_Vector p, _Vector q) => (p.$1 - q.$1, p.$2 - q.$2, p.$3 - q.$3);

/// Senkrecht auf beiden.
_Vector _cross(_Vector p, _Vector q) => (
  p.$2 * q.$3 - p.$3 * q.$2,
  p.$3 * q.$1 - p.$1 * q.$3,
  p.$1 * q.$2 - p.$2 * q.$1,
);

/// [p] mit der Länge [factor].
_Vector _scaled(_Vector p, double factor) {
  final length = sqrt(_dot(p, p));
  return (
    p.$1 / length * factor,
    p.$2 / length * factor,
    p.$3 / length * factor,
  );
}
