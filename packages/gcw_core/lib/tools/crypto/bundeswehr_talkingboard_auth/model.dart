/// Authentisieren mit der Sprechtafel der Bundeswehr: geprüfte Eingabe.
library;

import '../../../src/files.dart';

typedef BundeswehrTalkingboardAuthModel = ({
  bool check,
  String callSign,

  /// V bis Z.
  String letter,

  /// Die drei Paare zum Prüfen.
  String code,

  /// Buchstabe des Rufzeichens zum Erstellen.
  String signLetter,
  String columns,
  String rows,
  String table,
  int seed,
  FileValue? file,
});
