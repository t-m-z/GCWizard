/// Visuelle Kryptografie: geprüfte Eingabe.
library;

import '../../../src/files.dart';

/// Beim Entschlüsseln sind [first] und [second] die beiden Folien, beim
/// Verschlüsseln das Bild und das Schlüsselbild.
typedef VisualCryptographyModel = ({
  FileValue first,
  FileValue? second,
  int offsetX,
  int offsetY,
  int scale,
  int pixelSize,
  int seed,
});
