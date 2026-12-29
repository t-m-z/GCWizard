/// Buchstaben als Zahlen. Tabellen der alten App.
library;

import '../../../src/result.dart';

final class LetterNumbers {
  /// Buchstaben für 1 bis 9, 10 bis 90 und 100 bis 900.
  final String ones;
  final String tens;
  final String hundreds;

  /// Andere Schreibweisen → Buchstabe der Tabelle.
  final Map<String, String> variants;

  const LetterNumbers(
    this.ones,
    this.tens,
    this.hundreds, {
    this.variants = const {},
  });

  /// Schreibt [number] von 1 bis 999: Hunderter, Zehner, Einer.
  String encode(int number) => [
    for (final (letters, digit) in [
      (hundreds, number ~/ 100),
      (tens, number ~/ 10 % 10),
      (ones, number % 10),
    ])
      if (digit > 0) letters[digit - 1],
  ].join();

  int? valueOf(String letter) {
    final char = variants[letter] ?? letter;
    for (final (letters, unit) in [(ones, 1), (tens, 10), (hundreds, 100)]) {
      final index = letters.indexOf(char);
      if (index >= 0) return (index + 1) * unit;
    }
    return null;
  }

  /// Zählt die Werte der Buchstaben zusammen. Damit gelten auch Schreibweisen
  /// wie `טו` (9 + 6) für 15 oder `תק` (400 + 100) für 500. Zahlzeichen und
  /// Leerzeichen zählen nicht.
  Result<int> decode(String text) {
    var sum = 0;
    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      if (_marks.hasMatch(char)) continue;
      final value = valueOf(char.toLowerCase());
      if (value == null) {
        return Err(
          AppException(
            'error_alphabet_number_systems_character',
            fields: {'field': 'letters', 'character': char},
          ),
        );
      }
      sum += value;
    }
    return Ok(sum);
  }
}

/// Leerzeichen, Geresch und Gerschajim (U+05F3, U+05F4), griechisches
/// Zahlzeichen (U+0374, U+02B9) und was man dafür tippt.
final _marks = RegExp('[\\s\u05F3\u05F4\u0374\u02B9\u00B4\u2019\u2032\'"]');

const letterNumbers = {
  'hebrew': LetterNumbers('אבגדהוזחט', 'יכלמנסעפצ', 'קרשתךםןףץ'),
  // https://de.wikipedia.org/wiki/Milesisches_System. Für die 6 schreibt die
  // alte App Schluss-Sigma (ς), das dem Stigma (ϛ) gleicht.
  'milesian': LetterNumbers(
    'αβγδεςζηθ',
    'ικλμνξοπϟ',
    'ρστυφχψωϡ',
    variants: {
      '\u03DB': 'ς', // Stigma
      '\u03DD': 'ς', // Digamma
      '\u03D9': 'ϟ', // archaisches Koppa
      '\u0373': 'ϡ', // archaisches Sampi
    },
  ),
};
