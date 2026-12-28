/// Chiffrierscheibe: geprüfte Eingabe.
library;

final class CipherWheelModel {
  final String input;

  /// [letter] hat den Wert [value]; daraus folgen alle anderen.
  final String letter;
  final int value;

  const CipherWheelModel(
    this.input, {
    required this.letter,
    required this.value,
  });
}
