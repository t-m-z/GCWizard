/// Intervallsuche: teilt die Erde in Zellen und verwirft alle, die die gesuchte
/// Bedingung nicht erfüllen können. Langsam, findet aber Randfälle, an denen
/// die geschlossenen Verfahren scheitern.
library;

import 'dart:collection';
import 'dart:math';

import '../../src/coordinate.dart';
import '../../src/ellipsoid.dart';
import 'vincenty.dart';

class Interval {
  final double a;
  final double b;

  Interval({required this.a, required this.b});

  bool equals(Interval i, {double accuracy = 0.0}) {
    return (i.a - a).abs() <= accuracy && (i.b - b).abs() <= accuracy;
  }

  @override
  String toString() {
    return '[a: $a; b: $b]';
  }
}

class CoordinateCell {
  Interval latInterval, lonInterval;
  Ellipsoid ellipsoid;

  Coordinate? _cellCenter;

  CoordinateCell({
    required this.latInterval,
    required this.lonInterval,
    required this.ellipsoid,
  });

  @override
  String toString() {
    return '[LatMin: ${radianToDeg(latInterval.a)}, LatMax: ${radianToDeg(latInterval.b)}; LonMin: ${radianToDeg(lonInterval.a)}, LonMax: ${radianToDeg(lonInterval.b)}]';
  }

  Coordinate get cellCenter {
    if (_cellCenter != null) return _cellCenter!;

    _cellCenter = Coordinate(
      radianToDeg((latInterval.a + latInterval.b) / 2),
      radianToDeg((lonInterval.a + lonInterval.b) / 2),
    );
    return _cellCenter!;
  }

  double get maxHeight {
    return vincentyInverse(
      Coordinate(radianToDeg(latInterval.a), radianToDeg(lonInterval.a)),
      Coordinate(radianToDeg(latInterval.b), radianToDeg(lonInterval.a)),
      ellipsoid,
    ).distance;
  }

  double get maxWidth {
    var widthTop = vincentyInverse(
      Coordinate(radianToDeg(latInterval.a), radianToDeg(lonInterval.a)),
      Coordinate(radianToDeg(latInterval.a), radianToDeg(lonInterval.b)),
      ellipsoid,
    ).distance;
    var widthBottom = vincentyInverse(
      Coordinate(radianToDeg(latInterval.b), radianToDeg(lonInterval.a)),
      Coordinate(radianToDeg(latInterval.b), radianToDeg(lonInterval.b)),
      ellipsoid,
    ).distance;
    return max(widthTop, widthBottom);
  }

  //upper approximated bound for max radius (maximum distance from cell center(half width, half height) to corners or center of edges)
  double get approxMaxRadius {
    var distances = <double>[];

    var latA = radianToDeg(latInterval.a);
    var latB = radianToDeg(latInterval.b);
    var lonA = radianToDeg(lonInterval.a);
    var lonB = radianToDeg(lonInterval.b);
    var latMiddle = radianToDeg((latInterval.a + latInterval.b) / 2);
    var lonMiddle = radianToDeg((lonInterval.a + lonInterval.b) / 2);

    distances.add(
      vincentyInverse(cellCenter, Coordinate(latA, lonA), ellipsoid).distance,
    );
    distances.add(
      vincentyInverse(cellCenter, Coordinate(latA, lonB), ellipsoid).distance,
    );
    distances.add(
      vincentyInverse(cellCenter, Coordinate(latB, lonA), ellipsoid).distance,
    );
    distances.add(
      vincentyInverse(cellCenter, Coordinate(latB, lonB), ellipsoid).distance,
    );
    distances.add(
      vincentyInverse(
        cellCenter,
        Coordinate(latMiddle, lonA),
        ellipsoid,
      ).distance,
    );
    distances.add(
      vincentyInverse(
        cellCenter,
        Coordinate(latMiddle, lonB),
        ellipsoid,
      ).distance,
    );
    distances.add(
      vincentyInverse(
        cellCenter,
        Coordinate(latA, lonMiddle),
        ellipsoid,
      ).distance,
    );
    distances.add(
      vincentyInverse(
        cellCenter,
        Coordinate(latB, lonMiddle),
        ellipsoid,
      ).distance,
    );
    distances.sort();

    return distances[distances.length - 1];
  }

  //Calculates an approx. upper bound of the distance from point P to any point within the cell
  //That means: All points of a cell are within a circle around the cell's center point M
  //with a radius, which is the approx. max distance to any point on the cell edges
  //--> The distances to P is the interval of distance(P, M) +- the radius.
  Interval distanceTo(Coordinate point) {
    //distance from point P to the cell center
    double distanceToCellCenter = vincentyInverse(
      point,
      cellCenter,
      ellipsoid,
    ).distance;

    return Interval(
      a: distanceToCellCenter - approxMaxRadius,
      b: distanceToCellCenter + approxMaxRadius,
    );
  }

  //Calculates a range of bearings any point within the cell to a point P
  //That means: The bearing from each cell corner to P is calculated. This is the basis
  //to get a range, which has to be interpreted clockwise.
  // Important: The range from 350° to 10° != range from 10° to 350°.
  // Ranges are not normalized, so the range [350, 10] in fact will be [350, 370]
  // If P is in the cell, than the resulting range is [0, 360]
  Interval bearingTo(Coordinate point) {
    //if point is in cell
    if (point.latitudeInRad > latInterval.a &&
        point.latitudeInRad < latInterval.b &&
        point.longitudeInRad > lonInterval.a &&
        point.longitudeInRad < lonInterval.b) {
      return Interval(a: 0.0, b: 360.0);
    }

    var cornerAA = Coordinate(
      radianToDeg(latInterval.a),
      radianToDeg(lonInterval.a),
    );
    var cornerAB = Coordinate(
      radianToDeg(latInterval.a),
      radianToDeg(lonInterval.b),
    );
    var cornerBA = Coordinate(
      radianToDeg(latInterval.b),
      radianToDeg(lonInterval.a),
    );
    var cornerBB = Coordinate(
      radianToDeg(latInterval.b),
      radianToDeg(lonInterval.b),
    );

    var bearings = <double>[];

    if (point != cornerAA)
      bearings.add(vincentyInverse(point, cornerAA, ellipsoid).bearingBToA);
    if (point != cornerAB)
      bearings.add(vincentyInverse(point, cornerAB, ellipsoid).bearingBToA);
    if (point != cornerBA)
      bearings.add(vincentyInverse(point, cornerBA, ellipsoid).bearingBToA);
    if (point != cornerBB)
      bearings.add(vincentyInverse(point, cornerBB, ellipsoid).bearingBToA);

    var maxAngle = 0.0;
    var lower = 0.0;
    var upper = 0.0;

    //Finding the right thresholds of the bounds, to define whether the bearing range
    //is [350,10] or [10,350]
    // The idea is: Usually it is not possible to find an angle > 180° between
    // an outside P to any two cell corners (in fact, this is only a nearing,
    // because of the ellipsoid shape, in some special cases this could be, nevertheless...)
    for (double bearingA in bearings) {
      for (double bearingB in bearings) {
        if (bearingA == bearingB) continue;

        var angle = bearingA - bearingB;
        var normalizedAngle = normalizeBearing(angle);

        if (normalizedAngle <= 180.0 && normalizedAngle > maxAngle) {
          maxAngle = normalizedAngle;
          lower = min(bearingA, bearingB);
          upper = max(bearingA, bearingB);
        }
      }
    }

    // Create the unnormalized bearings: [350, 10] -> [350, 370]
    for (double bearing in bearings) {
      if (bearing < lower || bearing > upper)
        return Interval(a: upper, b: lower + 360.0);
    }

    return Interval(a: lower, b: upper);
  }
}

abstract class IntervalCalculator {
  static const _maxCellCount = 10000;
  static const _deltaResults = 1e-5;

  List<Coordinate> results = [];
  final Queue<CoordinateCell> cells = Queue();
  final Ellipsoid ells;
  final double eps;
  bool _overlap = false;

  IntervalCalculator(this.ells, {this.eps = 1e-13});

  /// Kann die Zelle einen gesuchten Punkt enthalten?
  bool checkCell(CoordinateCell cell);

  bool _resultExists(Coordinate point) {
    for (Coordinate result in results) {
      double lat = result.latitudeInRad;
      double lon = result.longitudeInRad;

      if (((lat - point.latitudeInRad).abs() <= _deltaResults) &&
          (min(
                (lon - point.longitudeInRad).abs(),
                360 - (lon - point.longitudeInRad).abs(),
              ) <=
              _deltaResults)) {
        return true;
      }
    }

    return false;
  }

  void _divideCell(CoordinateCell cell) {
    var lat = cell.latInterval;
    var lon = cell.lonInterval;

    //Check if interval too small
    if ((lat.b - lat.a < eps) && (lon.b - lon.a < eps)) {
      var cellCenter = cell.cellCenter;

      if (!_resultExists(cellCenter)) {
        results.add(cellCenter);
      }
    } else {
      if (checkCell(cell) && (cells.length < _maxCellCount)) {
        if (cell.maxHeight > cell.maxWidth) {
          double mLat = (lat.a + lat.b) / 2;
          double overlapValue = _overlap ? (lat.b - lat.a) / 10 : 0;

          cells.add(
            CoordinateCell(
              latInterval: Interval(a: mLat - overlapValue, b: lat.b),
              lonInterval: lon,
              ellipsoid: ells,
            ),
          );
          cells.add(
            CoordinateCell(
              latInterval: Interval(a: lat.a, b: mLat + overlapValue),
              lonInterval: lon,
              ellipsoid: ells,
            ),
          );
        } else {
          double mLon = (lon.a + lon.b) / 2;
          double overlapValue = _overlap ? (lat.b - lat.a) / 20 : 0;

          cells.add(
            CoordinateCell(
              latInterval: lat,
              lonInterval: Interval(a: mLon - overlapValue, b: lon.b),
              ellipsoid: ells,
            ),
          );
          cells.add(
            CoordinateCell(
              latInterval: lat,
              lonInterval: Interval(a: lon.a, b: mLon + overlapValue),
              ellipsoid: ells,
            ),
          );
        }
      }
    }
  }

  //Splitting the initial whole-world-interval smaller pieces for
  //avoiding creepy effects on bearing calculations
  void _initializeCells(CoordinateCell cell, [int depth = 0]) {
    if (depth == 2) {
      cells.add(cell);
      return;
    }

    var lat = cell.latInterval;
    var lon = cell.lonInterval;

    double mLat = (lat.a + lat.b) / 2.0;
    double mLon = (lon.a + lon.b) / 2.0;

    _initializeCells(
      CoordinateCell(
        latInterval: Interval(a: lat.a, b: mLat),
        lonInterval: Interval(a: lon.a, b: mLon),
        ellipsoid: ells,
      ),
      depth + 1,
    );

    _initializeCells(
      CoordinateCell(
        latInterval: Interval(a: mLat, b: lat.b),
        lonInterval: Interval(a: lon.a, b: mLon),
        ellipsoid: ells,
      ),
      depth + 1,
    );

    _initializeCells(
      CoordinateCell(
        latInterval: Interval(a: lat.a, b: mLat),
        lonInterval: Interval(a: mLon, b: lon.b),
        ellipsoid: ells,
      ),
      depth + 1,
    );

    _initializeCells(
      CoordinateCell(
        latInterval: Interval(a: mLat, b: lat.b),
        lonInterval: Interval(a: mLon, b: lon.b),
        ellipsoid: ells,
      ),
      depth + 1,
    );
  }

  Future<List<Coordinate>> check([Future<void> Function()? checkpoint]) async {
    var easternCells = CoordinateCell(
      latInterval: Interval(a: -pi / 2.0, b: pi / 2.0),
      lonInterval: Interval(a: 0.0, b: pi),
      ellipsoid: ells,
    );

    var westernCells = CoordinateCell(
      latInterval: Interval(a: -pi / 2.0, b: pi / 2.0),
      lonInterval: Interval(a: -pi, b: 0.0),
      ellipsoid: ells,
    );

    _initializeCells(easternCells);
    _initializeCells(westernCells);

    var count = 0;
    while (cells.isNotEmpty) {
      if (checkpoint != null && count++ % 16 == 0) await checkpoint();
      _divideCell(cells.first);
      cells.removeFirst();
    }

    //when no result found, try with overlapped intervals
    // -> extremely slow for whatever purposes, but useful for edge cases
    if (results.isEmpty && _overlap == false) {
      _overlap = true;
      return check(checkpoint);
    }

    return results;
  }
}
