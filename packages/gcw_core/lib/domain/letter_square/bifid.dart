/// Bifid: Quadrat mit Transposition der Zeilen und Spalten.
library;

import 'letter_square.dart';

/// Zeichen, die nicht in [square] stehen, entfallen.
String bifid(String text, LetterSquare square, {required bool decrypt}) {
  final positions = square.positions(text);
  final n = positions.length;
  // Verschlüsseln: erst alle Zeilen, dann alle Spalten, daraus neue Paare.
  final digits = decrypt
      ? [
          for (final (row, column) in positions) ...[row, column],
        ]
      : [
          for (final (row, _) in positions) row,
          for (final (_, column) in positions) column,
        ];
  return [
    for (var i = 0; i < n; i++)
      decrypt
          ? square.at(digits[i], digits[n + i])
          : square.at(digits[2 * i], digits[2 * i + 1]),
  ].join();
}
