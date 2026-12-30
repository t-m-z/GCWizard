/// GCWizard Script: geprüfte Eingabe.
library;

import '../../../src/coords.dart';
import '../../../src/files.dart';

typedef GCWizardScriptModel = ({
  String script,
  String input,
  FileValue? file,

  /// Ohne Angabe beginnt das Skript bei 0° / 0°.
  CoordinateValue? start,
  DateTime now,
  int seed,
});
