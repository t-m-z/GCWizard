/// Mittelwert mehrerer Standortmessungen, übernommen aus der alten App
/// (ARC-027).
library;

import 'geodesy.dart';

/// Eine Messung; [accuracy] ist die Genauigkeit in Metern.
typedef Measurement = ({Coordinate point, double accuracy});

/// Mittelt [measurements]: Genaue Messungen zählen mehr, das Gewicht ist der
/// Kehrwert der Genauigkeit. Die Genauigkeit des Ergebnisses ist die mittlere
/// Entfernung jeder Messung vom Mittelwert zu ihrem Zeitpunkt.
Measurement averageMeasurements(
  List<Measurement> measurements,
  Ellipsoid ellipsoid,
) {
  final reference = measurements.first.point.longitude;
  var latitudes = 0.0, longitudes = 0.0, weights = 0.0, distances = 0.0;
  var average = measurements.first.point;
  for (final (:point, :accuracy) in measurements) {
    final weight = 1 / (accuracy == 0 ? 1 : accuracy);
    latitudes += point.latitude * weight;
    // Längen vom ersten Punkt aus, sonst mitteln sich 179° O und 179° W zu 0°.
    longitudes += normalizeLongitude(point.longitude - reference) * weight;
    weights += weight;
    average = Coordinate(
      latitudes / weights,
      normalizeLongitude(reference + longitudes / weights),
    );
    final distance = distanceBearing(point, average, ellipsoid).distance;
    distances += distance == 0 ? (accuracy == 0 ? 2 : accuracy) : distance;
  }
  return (point: average, accuracy: distances / measurements.length);
}
