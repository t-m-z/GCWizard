/// Strecke in gleich lange Abschnitte teilen: geprüfte Eingabe.
library;

import '../../../src/coords.dart';

typedef CoordsSegmentlineModel = ({
  CoordinateValue start,
  CoordinateValue end,
  int segments,
  String unit,
});
