/// Geodäte oder Loxodrome hinter einer gemeinsamen Schnittstelle: Die Tools
/// rechnen mit beiden gleich, nur die Linie unterscheidet sich.
library;

import 'dart:math';

import '../../src/map_scene.dart';
import 'geodesy.dart';
import 'rhumb_line.dart';

enum Course {
  /// Kürzeste Linie; ihre Richtung ändert sich unterwegs.
  geodetic(minStep: 500),

  /// Gleichbleibende Richtung; auf der Karte eine Gerade.
  rhumbline(minStep: 10000);

  const Course({required this.minStep});

  /// Kleinster Abstand der Zwischenpunkte auf der Karte in Metern.
  final double minStep;

  DistanceBearing distanceBearingOf(
    Coordinate a,
    Coordinate b,
    Ellipsoid ellipsoid,
  ) => switch (this) {
    geodetic => distanceBearing(a, b, ellipsoid),
    rhumbline => distanceBearingRhumb(a, b, ellipsoid),
  };

  /// Zielpunkt oder `null`, wenn es keinen gibt.
  Coordinate? project(
    Coordinate start,
    double bearing,
    double distance,
    Ellipsoid ellipsoid,
  ) => switch (this) {
    geodetic => projection(start, bearing, distance, ellipsoid),
    rhumbline => projectionRhumb(start, bearing, distance, ellipsoid),
  };

  /// Punkt, von dem aus Peilung und Entfernung nach [target] führen.
  Future<Coordinate?> projectBack(
    Coordinate target,
    double bearing,
    double distance,
    Ellipsoid ellipsoid, {
    Future<void> Function()? checkpoint,
  }) async => switch (this) {
    geodetic => await reverseProjection(
      target,
      bearing,
      distance,
      ellipsoid,
      checkpoint: checkpoint,
    ),
    // Die Richtung bleibt gleich, also führt die Gegenrichtung zurück.
    rhumbline => projectionRhumb(target, bearing + 180, distance, ellipsoid),
  };

  /// Die Linie von [a] nach [b] mit höchstens 2000 Abschnitten.
  MapLine line(Coordinate a, Coordinate b, Ellipsoid ellipsoid) {
    final (:distance, :bearing) = switch (distanceBearingOf(a, b, ellipsoid)) {
      final d => (distance: d.distance, bearing: d.bearingAToB),
    };
    final step = max(minStep, distance / 2000);
    // Ein Zwischenpunkt dicht vor [b] wäre nur Rundung (1000 m = 2 × 500 m).
    final last = distance - 0.001;
    return MapLine([
      a,
      for (var i = 1; i * step < last; i++)
        ?project(a, bearing, i * step, ellipsoid),
      b,
    ]);
  }
}
