/// Polybios-Chiffre lesen: Zeile und Spalte in einem Quadrat.
library;

import 'letter_square.dart';

/// Zeichen, die weder Zeile noch Spalte sind, zählen nicht.
String readPolybios(
  String input,
  LetterSquare square,
  String rows,
  String columns,
) {
  final labels = [
    for (final char in input.toUpperCase().split(''))
      if (rows.contains(char) || columns.contains(char)) char,
  ];
  final buffer = StringBuffer();
  for (var i = 0; i + 1 < labels.length; i += 2) {
    final row = rows.indexOf(labels[i]);
    final column = columns.indexOf(labels[i + 1]);
    if (row >= 0 && column >= 0) buffer.write(square.at(row, column));
  }
  return '$buffer';
}
