/// Playfair-Chiffre: Buchstabenpaare im Quadrat.
library;

import 'letter_square.dart';

LetterSquare playfairSquare(String key, String merge) =>
    LetterSquare(size: 5, key: _onlyLetters(key), merge: merge);

String playfair(String input, LetterSquare square, {required bool decrypt}) {
  var text = square.prepare(_onlyLetters(input));
  if (!decrypt) text = _separateDoubles(text);
  if (text.length.isOdd) text += _filler(text[text.length - 1]);
  // Gleiche Zeile: Nachbar rechts, gleiche Spalte: Nachbar darunter, sonst die
  // anderen Ecken des Rechtecks. Beim Entschlüsseln links und darüber.
  final step = decrypt ? -1 : 1;
  final positions = square.positions(text);
  final pairs = [
    for (var i = 0; i < positions.length; i += 2)
      switch ((positions[i], positions[i + 1])) {
        ((final r1, final c1), (final r2, final c2)) when r1 == r2 =>
          square.at(r1, (c1 + step) % 5) + square.at(r2, (c2 + step) % 5),
        ((final r1, final c1), (final r2, final c2)) when c1 == c2 =>
          square.at((r1 + step) % 5, c1) + square.at((r2 + step) % 5, c2),
        ((final r1, final c1), (final r2, final c2)) =>
          square.at(r1, c2) + square.at(r2, c1),
      },
  ];
  return pairs.join(decrypt ? '' : ' ');
}

String _onlyLetters(String text) =>
    text.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');

/// Zwischen zwei gleiche Buchstaben eines Paares kommt ein Füllbuchstabe.
String _separateDoubles(String text) {
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    buffer.write(text[i]);
    if (i + 1 == text.length || buffer.length.isEven) continue;
    if (text[i] == text[i + 1]) buffer.write(_filler(text[i]));
  }
  return '$buffer';
}

String _filler(String letter) => letter == 'X' ? 'Q' : 'X';
