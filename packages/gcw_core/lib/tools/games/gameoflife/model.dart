/// Spiel des Lebens: geprüfte Eingabe.
library;

import '../../../src/files.dart';

typedef GameOfLifeModel = ({
  String input,
  FileValue? file,
  int width,
  int height,
  int steps,
  String rules,
  String survive,
  String birth,
  String edge,
});
