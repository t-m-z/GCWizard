/// Atbasch: geprüfte Eingabe.
library;

final class AtbashModel {
  final String input;

  /// Hebräisches Alphabet in lateinischer Umschrift statt A bis Z.
  final bool historic;

  const AtbashModel(this.input, {required this.historic});
}
