/// Buchstabenwerte: Modell. Ein **Record** statt Klasse: Für Werte ohne eigenes
/// Verhalten reicht das (Dart 3).
library;

typedef AlphabetValuesModel = ({
  String input,
  String alphabet,
  String customAlphabet,
  int offset,
  bool reverse,

  /// Summen je Wortgruppe statt für den ganzen Text.
  bool groups,
});
