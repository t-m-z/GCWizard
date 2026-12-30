/// Beitrag zum Erweiterungspunkt „Alphabete“ (EXT-040).
///
/// Ein neues Alphabet ist ein Datensatz hier oder in der Beitragsdatei eines
/// anderen Tool-Ordners. Jedes Tool mit einem Feld `AlphabetFieldKind` bietet
/// es danach automatisch an.
library;

import '../../../../src/alphabets.dart';

/// Die Buchstaben, durch Leerzeichen getrennt, haben die Werte 1, 2, 3 …
Map<String, List<int>> _row(String letters) => {
  for (final (i, letter) in letters.split(' ').indexed) letter: [i + 1],
};

final _latin = _row('A B C D E F G H I J K L M N O P Q R S T U V W X Y Z');

/// Buchstaben mit Akzent zählen wie ohne. Die Reihenfolge zählt, wenn das
/// Alphabet rückwärts gilt; `Ç` steht wie in der alten App am Ende.
const _french = {
  'À': [1],
  'Â': [1],
  'É': [5],
  'È': [5],
  'Ê': [5],
  'Ë': [5],
  'Î': [9],
  'Ï': [9],
  'Ô': [15],
  'Ù': [21],
  'Û': [21],
  'Ü': [21],
  'Ÿ': [25],
};

final List<AlphabetInfo> alphabetsContributions = [
  AlphabetInfo('az', 'alphabet.az', _latin),
  AlphabetInfo('de', 'alphabet.de', {
    ..._latin,
    'Ä': const [27],
    'Ö': const [28],
    'Ü': const [29],
    'ß': const [30],
  }),
  AlphabetInfo('de_ae', 'alphabet.de_ae', {
    ..._latin,
    'Ä': const [1, 5],
    'Ö': const [15, 5],
    'Ü': const [21, 5],
    'ß': const [19, 19],
  }),
  AlphabetInfo('de_sum', 'alphabet.de_sum', {
    ..._latin,
    'Ä': const [6],
    'Ö': const [20],
    'Ü': const [26],
    'ß': const [38],
  }),
  AlphabetInfo('da', 'alphabet.da', {
    ..._latin,
    'Æ': const [27],
    'Ø': const [28],
    'Å': const [29],
  }),
  AlphabetInfo('en', 'alphabet.en', {
    ..._latin,
    'Ï': const [9],
  }),
  AlphabetInfo('fr', 'alphabet.fr', {
    ..._latin,
    ..._french,
    'Æ': const [1, 5],
    'Œ': const [15, 5],
    'Ç': const [3],
  }),
  AlphabetInfo('fr_sum', 'alphabet.fr_sum', {
    ..._latin,
    ..._french,
    'Æ': const [6],
    'Œ': const [20],
    'Ç': const [3],
  }),
  AlphabetInfo(
    'pl',
    'alphabet.pl',
    _row('A Ą B C Ć D E Ę F G H I J K L Ł M N Ń O Ó P R S Ś T U W Y Z Ź Ż'),
  ),
  AlphabetInfo(
    'es_ch',
    'alphabet.es_ch',
    _row('A B C CH D E F G H I J K L LL M N Ñ O P Q R S T U V W X Y Z'),
  ),
  AlphabetInfo(
    'es',
    'alphabet.es',
    _row('A B C D E F G H I J K L M N Ñ O P Q R S T U V W X Y Z'),
  ),
  AlphabetInfo(
    'el',
    'alphabet.el',
    _row('Α Β Γ Δ Ε Ζ Η Θ Ι Κ Λ Μ Ν Ξ Ο Π Ρ Σ Τ Υ Φ Χ Ψ Ω'),
  ),
  AlphabetInfo(
    'el_accents',
    'alphabet.el_accents',
    _row('Α Ά Β Γ Δ Ε Έ Ζ Η Ή Θ Ι Ί Κ Λ Μ Ν Ξ Ο Ό Π Ρ Σ Τ Υ Ύ Φ Χ Ψ Ω Ώ'),
  ),
  AlphabetInfo(
    'ru',
    'alphabet.ru',
    _row('А Б В Г Д Е Ё Ж З И Й К Л М Н О П Р С Т У Ф Х Ц Ч Ш Щ Ъ Ы Ь Э Ю Я'),
  ),
];
