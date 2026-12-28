/// Wegpunktprojektion: Modell.
library;

import '../../../domain/coordinates/course.dart';
import '../../../src/coords.dart';

final class WaypointProjectionModel {
  /// Geodäte oder Loxodrome.
  final Course course;
  final CoordinateValue start;
  final double distance;
  final String unit;

  /// Peilung in Grad.
  final double bearing;

  /// Rückwärts: Gesucht ist der Punkt, von dem aus Peilung und Entfernung zur
  /// eingegebenen Koordinate führen.
  final bool reverse;
  const WaypointProjectionModel({
    required this.course,
    required this.start,
    required this.distance,
    required this.unit,
    required this.bearing,
    required this.reverse,
  });
}
