/// Buchstabenwerte: Modell. Ein **Record** statt Klasse – für drei Werte ohne
/// eigenes Verhalten reicht das (Dart 3). Felder: `input`, `alphabet`,
/// `custom_alphabet`.
library;

typedef AlphabetValuesModel = ({
  String input,
  String alphabet,
  String customAlphabet,
});
