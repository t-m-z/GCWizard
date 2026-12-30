/// Koordinaten mit Variablen und Formeln: geprüfte Eingabe.
library;

import '../../../src/coords.dart';

typedef CoordsVariablecoordinateModel = ({
  String coordinate,
  String variables,
  bool padLeft,
  String bearing,
  String distance,
  String unit,
  bool reverse,
  Ellipsoid ellipsoid,
});
