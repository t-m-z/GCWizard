/// Gronsfeld-Chiffre, Vigenère mit Ziffern als Schlüssel: geprüfte Eingabe.
library;

typedef GronsfeldModel = ({
  String input,
  String key,
  bool autokey,
  int firstValue,
});
