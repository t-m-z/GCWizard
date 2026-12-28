/// Beghilos: geprüfte Eingabe.
library;

final class BeghilosModel {
  final String input;

  /// 6 und 9 im Text vertauschen.
  final bool nineToSix;

  /// Die Anzeige auf den Kopf stellen, damit das Wort lesbar ist.
  final bool upsideDown;

  const BeghilosModel(
    this.input, {
    required this.nineToSix,
    required this.upsideDown,
  });
}
