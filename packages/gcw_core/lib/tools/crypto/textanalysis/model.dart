/// Zeichen und Wörter zählen: geprüfte Eingabe.
library;

typedef TextAnalysisModel = ({
  String input,
  Set<String> groups,
  bool caseSensitive,
  bool grouped,
  bool byCount,
});
