/// Symbole in einem Bild durch Text ersetzen: geprüfte Eingabe.
library;

import '../../../src/files.dart';

/// [source]: woher die Buchstaben kommen, bei einer Sprache ihr Kürzel.
/// [black], [same] und [match] in Prozent, [gap] in Prozent der größten Breite.
typedef SymbolReplacerModel = ({
  FileValue file,
  String source,
  String table,
  int black,
  int gap,
  int same,
  int match,
  String letters,
});
