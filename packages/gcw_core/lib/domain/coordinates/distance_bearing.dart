/// Ergebnis der Entfernungsrechnung zwischen zwei Punkten A und B.
library;

final class DistanceBearing {
  /// Meter.
  final double distance;

  /// Peilungen in Grad.
  final double bearingAToB;
  final double bearingBToA;
  const DistanceBearing({
    required this.distance,
    required this.bearingAToB,
    required this.bearingBToA,
  });

  @override
  String toString() =>
      'DistanceBearing($distance m, $bearingAToB°, $bearingBToA°)';
}
