/// Verschleiern mit der Sprechtafel der Bundeswehr: geprüfte Eingabe.
library;

import '../../../src/files.dart';

typedef BundeswehrTalkingboardCodeModel = ({
  String input,
  String columns,
  String rows,

  /// Nur zum Verschleiern.
  int? seed,
  FileValue? file,
});
