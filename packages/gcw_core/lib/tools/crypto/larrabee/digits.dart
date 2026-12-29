/// Ziffern als Buchstaben: `Q`, die Anzahl und die Ziffern (A = 1 … J = 0).
/// `3750` wird `QDCGEJ`. Je Block höchstens neun Ziffern.
library;

const _digits = '1234567890';
const _letters = 'ABCDEFGHIJ';

String digitsToLetters(String text) =>
    text.replaceAllMapped(RegExp(r'\d{1,9}'), (match) {
      final digits = match[0]!;
      return [
        'Q',
        _letters[digits.length - 1],
        for (final digit in digits.split('')) _letters[_digits.indexOf(digit)],
      ].join();
    });

/// Umkehrung. Fehlen nach der Anzahl Ziffern, bleibt der Text stehen.
String lettersToDigits(String text) => text.replaceAllMapped(
  RegExp('Q([A-I])([A-J]+)', caseSensitive: false),
  (match) {
    final count = _letters.indexOf(match[1]!.toUpperCase()) + 1;
    final letters = match[2]!;
    if (letters.length < count) return match[0]!;
    return [
      for (final letter in letters.substring(0, count).split(''))
        _digits[_letters.indexOf(letter.toUpperCase())],
      letters.substring(count),
    ].join();
  },
);
