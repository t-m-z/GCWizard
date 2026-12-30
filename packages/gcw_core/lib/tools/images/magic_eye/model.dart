/// Magisches Auge: geprüfte Eingabe.
library;

import '../../../src/files.dart';

/// [offset] 0 heißt: selbst finden. [pattern] gilt nur bei [texture] `image`.
typedef MagicEyeModel = ({
  FileValue file,
  int offset,
  String texture,
  FileValue? pattern,
  int seed,
});
