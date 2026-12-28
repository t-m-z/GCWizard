/// Eingaben dieses Prüfziffern-Tools.
library;

final class CheckDigitsCheckNumberModel {
  final String member;

  /// Ohne Leerzeichen und Bindestriche, in Großbuchstaben.
  final String number;
  const CheckDigitsCheckNumberModel({
    required this.member,
    required this.number,
  });
}
