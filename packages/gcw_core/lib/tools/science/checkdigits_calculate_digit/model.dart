/// Eingaben dieses Prüfziffern-Tools.
library;

final class CheckDigitsCalculateDigitModel {
  final String member;

  /// Ohne Leerzeichen und Bindestriche, in Großbuchstaben.
  final String number;
  const CheckDigitsCalculateDigitModel({
    required this.member,
    required this.number,
  });
}
