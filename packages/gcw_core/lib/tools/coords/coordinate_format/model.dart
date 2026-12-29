/// Koordinatenformat: Modell (Text und Format der Eingabe).
library;

import '../../../src/coords.dart';

final class CoordinateModel {
  final CoordinateValue input;

  /// Ob das Ergebnis zusätzlich in jedem Format erscheint.
  final bool all;
  const CoordinateModel(this.input, {required this.all});
}
