/// Morsecode in animierten Bildern: geprüfte Eingabe.
library;

import '../../../src/files.dart';

typedef AnimatedImageMorseCodeModel = ({
  FileValue? file,
  String signals,
  String text,
  FileValue? on,
  FileValue? off,
  FileValue? more,
  int dot,
  String start,
  String end,
  int loops,
  int scale,
});
