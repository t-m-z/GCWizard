/// Welche Zeichen über, neben oder hinter den Ziffern liegen.
library;

/// Eine Tastatur: [symbols] für die Ziffern 1 bis 9 und 0, dazu in [others]
/// weitere Zeichen, die auf eine Ziffer führen.
typedef NumberRow = ({
  String nameKey,
  String symbols,
  Map<String, String> others,
});

const numberRows = <NumberRow>[
  (
    nameKey: 'keyboard_numbers.name_qwertz_ristome_dvorak',
    symbols: '!"§\$%&/()=',
    others: {'²': '2', '³': '3', '{': '7', '[': '8', ']': '9', '}': '0'},
  ),
  (nameKey: 'keyboard_numbers.name_neo', symbols: '°§ℓ»«\$€„“”', others: {}),
  (
    nameKey: 'keyboard_numbers.name_neo_3',
    symbols: '¹²³›‹¢¥‚‘’',
    others: {'₵': '6'},
  ),
  (
    nameKey: 'keyboard_numbers.name_neo_5',
    symbols: '₁₂₃♀♂⚥ϰ⟨⟩₀',
    others: {
      '¹': '1',
      '²': '2',
      '³': '3',
      '𝛘': '7',
      '〈': '8',
      '〉': '9',
      '𝛐': '0',
    },
  ),
  (nameKey: 'keyboard_numbers.name_neo_6', symbols: '¬∨∧⊥∡∥→∞∝∅', others: {}),
  (
    nameKey: 'keyboard_numbers.name_fra_azerty',
    symbols: '&é"\'(-è_çà',
    others: {
      '~': '2',
      '#': '3',
      '{': '4',
      '[': '5',
      '|': '6',
      '`': '7',
      '\\': '8',
      '^': '9',
      '@': '0',
    },
  ),
  (
    nameKey: 'keyboard_numbers.name_fra_bepo',
    symbols: '"«»()@+-/*',
    others: {
      '_': '1',
      '<': '2',
      '>': '3',
      '[': '4',
      ']': '5',
      '^': '6',
      '±': '7',
      '÷': '9',
      '×': '0',
    },
  ),
  (
    nameKey: 'keyboard_numbers.name_qwerty_us_int_colemak_dvorak',
    symbols: '!@#\$%^&*()',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_iphone_de',
    symbols: '-/:;()€&@"',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_iphone_en',
    symbols: '-/:;()\$&@"',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_iphone_1',
    symbols: '`|{}?%^*/’',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_iphone_2',
    symbols: '[]{}#%^*+=',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_iphone_3',
    symbols: '_\\|~<>\$£¥•',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_android_de',
    symbols: '@#€_&-+()/',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_android_en',
    symbols: '@#\$_&-+()/',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_android_samsung_1',
    symbols: '!@#€%^&*()',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_android_samsung_2',
    symbols: '+×÷=/_<>[]',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_android_samsung_3',
    symbols: '`~\\|{}\$£¥₩',
    others: {},
  ),
  (
    nameKey: 'keyboard_numbers.name_android_samsung_4',
    symbols: '•∙○●□■♤♡♢♧',
    others: {},
  ),
];

const _digits = '1234567890';

/// Zeichen ohne Entsprechung werden zu □, Leerzeichen und Punkte bleiben.
String digitsToSymbols(String text, NumberRow row) => _convert(
  text,
  (c) => c.length == 1 && _digits.contains(c)
      ? row.symbols[_digits.indexOf(c)]
      : null,
);

/// Umkehrung von [digitsToSymbols].
String symbolsToDigits(String text, NumberRow row) => _convert(text, (c) {
  final index = row.symbols.indexOf(c);
  return index >= 0 ? _digits[index] : row.others[c];
});

String _convert(String text, String? Function(String) convert) => [
  for (final rune in text.runes)
    if (String.fromCharCode(rune) case final c)
      ' .\n'.contains(c) ? c : convert(c) ?? '□',
].join();
