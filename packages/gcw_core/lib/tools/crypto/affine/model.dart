/// Affine Chiffre: geprüfte Eingabe.
library;

final class AffineModel {
  final String input;

  /// Faktor, teilerfremd zu 26.
  final int keyA;

  /// Verschiebung, 0 bis 25.
  final int keyB;

  const AffineModel(this.input, {required this.keyA, required this.keyB});
}
