/// Koordinatenformat: Modell (Format + Eingabe).
library;

final class CoordinateModel {
  final String formatKey;
  final String input;
  final String? subtype;
  const CoordinateModel({
    required this.formatKey,
    required this.input,
    this.subtype,
  });
}
