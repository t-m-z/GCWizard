/// Eingaben dieses Prüfziffern-Tools.
library;

final class CheckDigitsCalculateNumberModel {
  final String member;

  /// Ohne Leerzeichen und Bindestriche, in Großbuchstaben.
  final String number;
  const CheckDigitsCalculateNumberModel({
    required this.member,
    required this.number,
  });
}
