/// Winkel zwischen zwei Peilungen in gleiche Teile teilen: geprüfte Eingabe.
library;

import '../../../src/coords.dart';

typedef CoordsSegmentbearingsModel = ({
  CoordinateValue start,
  String bearing1,
  String bearing2,
  int segments,
  double distance,
  String unit,
});
