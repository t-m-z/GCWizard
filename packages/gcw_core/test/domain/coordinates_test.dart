// Geodätische Rechnung (domain/coordinates). Fälle aus den Tests der alten App
// (karney_test, projection_test, coordinate_cell_test); die Zufallsläufe dort
// ersetzt hier ein fester Startwert.
import 'dart:math';

import 'package:gcw_core/domain/coordinates/geodesy.dart';
import 'package:gcw_core/domain/coordinates/geographic_lib.dart';
import 'package:gcw_core/domain/coordinates/intervals.dart';
import 'package:gcw_core/domain/coordinates/vincenty.dart';
import 'package:test/test.dart';

const _wgs84 = Ellipsoid.wgs84;

/// Hin- und Rückweg nach Karney müssen beide Punkte wieder treffen.
void _expectRoundtrip(Coordinate a, Coordinate b) {
  final inverse = distanceBearing(a, b, _wgs84);
  final toB = geodeticDirect(a, inverse.bearingAToB, inverse.distance, _wgs84);
  final toA = geodeticDirect(b, inverse.bearingBToA, inverse.distance, _wgs84);
  for (final (actual, expected) in [
    (Coordinate(toB.lat2, toB.lon2), b),
    (Coordinate(toA.lat2, toA.lon2), a),
  ]) {
    expect(
      equalsCoordinate(actual, expected, tolerance: 1e-7),
      isTrue,
      reason: '$a -> $b: $actual statt $expected',
    );
  }
}

void main() {
  final grid = [
    for (var lat = -90.0; lat <= 90; lat += 22.5)
      for (var lon = -180.0; lon <= 180; lon += 45) Coordinate(lat, lon),
  ];

  test('Hin- und Rückrechnung nach Karney im Gitter', () {
    for (final a in grid) {
      for (final b in grid) {
        _expectRoundtrip(a, b);
      }
    }
  });

  test('Hin- und Rückrechnung nach Karney mit zufälligen Punkten', () {
    final random = Random(1);
    Coordinate next() => Coordinate(
      random.nextDouble() * 180 - 90,
      random.nextDouble() * 360 - 180,
    );
    for (var i = 0; i < 20000; i++) {
      _expectRoundtrip(next(), next());
    }
  });

  test('Vincenty und Karney stimmen abseits der Gegenpunkte überein', () {
    for (final a in grid) {
      for (final b in grid) {
        final karney = distanceBearing(a, b, _wgs84);
        // Nahe am Gegenpunkt ist Vincenty bekannt ungenau, bei gleichen
        // Punkten ist die Peilung beliebig.
        if (karney.distance == 0 || karney.distance > 19900000) continue;
        final vincenty = vincentyInverse(a, b, _wgs84);
        expect(vincenty.distance, closeTo(karney.distance, 1e-4));
        for (final (x, y) in [
          (karney.bearingAToB, vincenty.bearingAToB),
          (karney.bearingBToA, vincenty.bearingBToA),
        ]) {
          expect(
            equalsBearing(x, y, tolerance: 1e-4),
            isTrue,
            reason: '$a -> $b: $x statt $y',
          );
        }
      }
    }
  });

  group('Rückwärtsprojektion', () {
    final cases =
        <({Coordinate target, Coordinate start, double bearing, double m})>[
          (
            target: const Coordinate(-67.54191968624406, 178.01621612330604),
            start: const Coordinate(-67.48849337725231, 177.43970441425847),
            bearing: 103.87456562228434,
            m: 25325.028166351105,
          ),
          (
            target: const Coordinate(67.52065020309101, 116.15017978871731),
            start: const Coordinate(67.46333237570478, 114.91858552958274),
            bearing: 82.5065605601814,
            m: 53020.22653140148,
          ),
          (
            target: const Coordinate(75.96130646717049, 83.13727857890729),
            start: const Coordinate(75.93570642257264, 85.6363578154352),
            bearing: 273.62677269316185,
            m: 67813.25176684314,
          ),
          (
            target: const Coordinate(73.72400894425445, 78.32961501166722),
            start: const Coordinate(67.48990578579877, 41.6956772704653),
            bearing: 46.33023075527244,
            m: 1492701.569869107,
          ),
          (
            target: const Coordinate(19.793545607027113, -52.008335207337154),
            start: const Coordinate(16.86823975391602, -21.715970998711896),
            bearing: 280.50657372921285,
            m: 3214178.0255869143,
          ),
          (
            target: const Coordinate(-78.35656674071589, -70.35858934072675),
            start: const Coordinate(6.13284033603278, -123.91294932358062),
            bearing: 170.61935386006067,
            m: 9902447.165614301,
          ),
          (
            target: const Coordinate(50.9824, 11.0930833333),
            start: const Coordinate(37.459265, -78.848104),
            bearing: 45.631928848,
            m: 6885736.0,
          ),
          (
            target: const Coordinate(52.2861344, 13.4839812334),
            start: const Coordinate(52.28521511, 13.518545),
            bearing: 272.4969693,
            m: 2360.8896896,
          ),
        ];
    for (final c in cases) {
      test('${c.target}, ${c.bearing}°, ${c.m} m', () async {
        final actual = await reverseProjection(
          c.target,
          c.bearing,
          c.m,
          _wgs84,
        );
        expect(actual, isNotNull);
        expect(
          equalsCoordinate(actual!, c.start, tolerance: 1e-5),
          isTrue,
          reason: '$actual',
        );
      });
    }

    test('Entfernung 0 und Peilung nach Norden', () async {
      const target = Coordinate(50, 8);
      expect(await reverseProjection(target, 77, 0, _wgs84), target);
      final south = await reverseProjection(target, 0, 1000, _wgs84);
      expect(south!.latitude, lessThan(50));
      expect(south.longitude, closeTo(8, 1e-9));
    });

    test('die Intervallsuche ruft den Prüfpunkt auf', () async {
      var calls = 0;
      // So weit reicht keine Geodäte zurück; die Suche muss alles prüfen.
      await reverseProjection(
        const Coordinate(89.9, 0),
        90,
        9000000,
        _wgs84,
        checkpoint: () async => calls++,
      );
      expect(calls, greaterThan(0));
    });
  });

  test('Projektion: Entfernung 0, negative Peilung, Datumsgrenze', () {
    const start = Coordinate(0, 179.9);
    expect(projection(start, 45, 0, _wgs84), start);
    expect(
      equalsCoordinate(
        projection(start, -90, 5000, _wgs84),
        projection(start, 270, 5000, _wgs84),
      ),
      isTrue,
    );
    expect(projection(start, 90, 50000, _wgs84).longitude, lessThan(-179));
  });

  test('Zellen: Peilungsbereich von einem Punkt auf der Kante', () {
    final side = Interval(a: degToRadian(-10), b: degToRadian(10));
    final cell = CoordinateCell(
      latInterval: side,
      lonInterval: side,
      ellipsoid: _wgs84,
    );
    final range = cell.bearingTo(const Coordinate(10, 2));
    expect([range.a.floor(), range.b.floor()], [270, 448]);
  });

  group('Normalisieren und Vergleichen', () {
    test('Breite über den Pol dreht die Länge', () {
      expect(normalizeCoordinate(92, 10), const Coordinate(88, -170));
      expect(normalizeCoordinate(-92, 10), const Coordinate(-88, -170));
      expect(normalizeCoordinate(181, 0), const Coordinate(-1, 180));
      expect(normalizeCoordinate(361, 0), const Coordinate(1, 0));
      expect(normalizeCoordinate(-90, -180), const Coordinate(-90, 180));
      expect(normalizeCoordinate(double.infinity, 0).latitude, isNaN);
    });

    test('Pole und Datumsgrenze', () {
      expect(
        equalsCoordinate(const Coordinate(90, 5), const Coordinate(90, 99)),
        isTrue,
      );
      expect(
        equalsCoordinate(const Coordinate(1, 180), const Coordinate(1, -180)),
        isTrue,
      );
      expect(
        equalsCoordinate(const Coordinate(1, 2), const Coordinate(2, 1)),
        isFalse,
      );
      expect(equalsBearing(359.9999999999999, 0), isTrue);
      expect(equalsBearing(10, 11), isFalse);
    });
  });

  test('Ellipsoide: Namen eindeutig, WGS84 vorn', () {
    expect(allEllipsoids.first, Ellipsoid.wgs84);
    expect({for (final e in allEllipsoids) e.name}, hasLength(74));
    expect(ellipsoidByName('Bessel 1841')!.a, 6377397.155);
    expect(ellipsoidByName('Atlantis'), isNull);
  });
}
