/// Distanz und Peilung: Modell.
library;

import '../../../domain/coordinates/course.dart';
import '../../../src/coords.dart';

final class DistanceBearingModel {
  /// Geodäte oder Loxodrome.
  final Course course;
  final CoordinateValue a;
  final CoordinateValue b;

  /// Einheit der ausgegebenen Distanz.
  final String unit;
  const DistanceBearingModel(this.course, this.a, this.b, this.unit);
}
