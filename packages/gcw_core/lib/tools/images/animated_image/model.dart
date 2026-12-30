/// Animierte Bilder: geprüfte Eingabe.
library;

import '../../../src/files.dart';

typedef AnimatedImageModel = ({
  /// Beim Zerlegen eine, beim Zusammensetzen bis zu vier Dateien.
  List<FileValue> files,
  String sequence,
  int duration,
  bool back,
  int total,
  int loops,
  int scale,
});
