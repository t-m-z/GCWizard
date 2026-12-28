/// Caesar-Chiffre: geprüfte Eingabe.
library;

final class CaesarModel {
  final String input;

  /// Verschiebung im Alphabet; jede ganze Zahl ist erlaubt.
  final int key;

  const CaesarModel(this.input, this.key);
}
