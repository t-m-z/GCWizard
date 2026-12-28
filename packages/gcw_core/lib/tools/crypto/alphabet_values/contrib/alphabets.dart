/// Beitrag zum Erweiterungspunkt „Alphabete“ (EXT-040).
///
/// Ein neues Alphabet ist ein Datensatz hier oder in der Beitragsdatei eines
/// anderen Tool-Ordners. Jedes Tool mit einem Feld `AlphabetFieldKind` bietet
/// es danach automatisch an.
library;

import '../../../../src/alphabets.dart';

/// A = 1 … Z = 26. `for` in einer Map-Literal-Konstante ist nicht `const`
/// möglich; darum `final` (wird einmal beim ersten Zugriff gebaut).
final Map<String, int> _latin = {
  for (var i = 0; i < 26; i++) String.fromCharCode(0x41 + i): i + 1,
};

final List<AlphabetInfo> alphabetsContributions = [
  AlphabetInfo('az', 'alphabet.az', _latin),
  AlphabetInfo('de', 'alphabet.de', {
    ..._latin,
    'Ä': 27,
    'Ö': 28,
    'Ü': 29,
    'ß': 30,
  }),
];
