/// AMSCO-Chiffre: geprüfte Eingabe.
library;

final class AmscoModel {
  final String input;

  /// Reihenfolge der Spalten, z. B. `52413`. Leerzeichen zählen nicht.
  final String key;

  /// Enthält das erste Feld ein Zeichen (statt zwei)?
  final bool oneCharStart;

  const AmscoModel(this.input, this.key, {required this.oneCharStart});
}
