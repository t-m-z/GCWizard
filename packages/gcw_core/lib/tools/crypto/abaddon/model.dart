/// Abaddon-Code: geprüfte Eingabe.
library;

final class AbaddonModel {
  final String input;

  /// Zeichen, die für ¥, µ und þ stehen.
  final String yen;
  final String my;
  final String thorn;

  const AbaddonModel(
    this.input, {
    required this.yen,
    required this.my,
    required this.thorn,
  });
}
