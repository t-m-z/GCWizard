/// Römische Zahlen mit und ohne Subtraktionsregel.
library;

import '../substitution/substitution.dart';

const romanValues = {
  'M': 1000, 'D': 500, 'C': 100, 'L': 50, 'X': 10, 'V': 5, 'I': 1, //
};

/// Kurze Schreibweise → Schreibweise nur mit Addition.
const _short = {
  'CM': 'DCCCC',
  'CD': 'CCCC',
  'XC': 'LXXXX',
  'XL': 'XXXX',
  'IX': 'VIIII',
  'IV': 'IIII',
};

String writeRoman(int number, {required bool subtract}) {
  final text = StringBuffer();
  for (final MapEntry(:key, :value) in romanValues.entries) {
    text.write(key * (number ~/ value));
    number %= value;
  }
  return subtract
      ? substitution('$text', {
          for (final MapEntry(:key, :value) in _short.entries) value: key,
        })
      : '$text';
}

int readRoman(String numeral, {required bool subtract}) =>
    (subtract ? substitution(numeral, _short) : numeral)
        .split('')
        .fold(0, (sum, digit) => sum + romanValues[digit]!);
