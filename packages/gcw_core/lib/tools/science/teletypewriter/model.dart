/// Fernschreiber: geprüfte Eingabe.
library;

final class TeletypewriterModel {
  final String member;
  final String input;

  /// Codes als Binärzahlen statt dezimal.
  final bool binary;
  const TeletypewriterModel({
    required this.member,
    required this.input,
    required this.binary,
  });
}
