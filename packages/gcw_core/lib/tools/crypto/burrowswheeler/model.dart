/// Burrows-Wheeler-Transformation: geprüfte Eingabe.
library;

final class BurrowsWheelerModel {
  final String input;

  /// Zeichen, das den Index markiert; `null` = der Index ist eine Nummer.
  final String? symbol;

  /// Nummer der Zeile ab 1. Gilt nur beim Dekodieren ohne [symbol].
  final int index;

  const BurrowsWheelerModel(
    this.input, {
    required this.symbol,
    required this.index,
  });
}
