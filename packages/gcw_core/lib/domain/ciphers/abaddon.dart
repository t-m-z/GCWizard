/// Abaddon-Code: Text ↔ Dreiergruppen (TOOL-006). Übernommen aus der alten App;
/// gleiche Eingaben liefern gleiche Ergebnisse.
library;

import '../substitution/substitution.dart';
import '../text/text.dart';

const _yen = '\u00A5'; // ¥
const _my = '\u00B5'; // µ
const _thorn = '\u00FE'; // þ

const _codes = {
  'A': '¥¥µ',
  'B': '¥þ¥',
  'C': 'þµµ',
  'D': 'µµþ',
  'E': 'µ¥µ',
  'F': 'µµ¥',
  'G': 'µþþ',
  'H': 'þµ¥',
  'I': '¥¥¥',
  'J': 'µþµ',
  'K': '¥þµ',
  'L': 'µ¥¥',
  'M': 'þ¥¥',
  'N': '¥¥þ',
  'O': 'þþþ',
  'P': 'þþ¥',
  'Q': '¥þþ',
  'R': 'þþµ',
  'S': 'þµþ',
  'T': 'þ¥µ',
  'U': 'µµµ',
  'V': '¥µ¥',
  'W': 'µþ¥',
  'X': 'µ¥þ',
  'Y': '¥µþ',
  'Z': 'þ¥þ',
  ' ': '¥µµ',
};
final _letters = {for (final e in _codes.entries) e.value: e.key};

/// Text → Dreiergruppen. Zeichen ohne Code entfallen. [yen], [my] und [thorn]
/// stehen in der Ausgabe für ¥, µ und þ.
String encodeAbaddon(
  String input, {
  String yen = _yen,
  String my = _my,
  String thorn = _thorn,
}) {
  final code = normalizeUmlauts(input)
      .toUpperCase()
      .split('')
      .map((char) => _codes[char] ?? '')
      .join();
  return substitution(code, {_yen: yen, _my: my, _thorn: thorn});
}

/// Dreiergruppen → Text. Andere Zeichen, unbekannte Gruppen und ein
/// unvollständiger Rest entfallen.
String decodeAbaddon(
  String input, {
  String yen = _yen,
  String my = _my,
  String thorn = _thorn,
}) {
  final code = substitution(input, {
    yen: _yen,
    my: _my,
    thorn: _thorn,
  }).replaceAll(RegExp('[^$_yen$_my$_thorn]'), '');
  return [
    for (var i = 0; i + 3 <= code.length; i += 3)
      _letters[code.substring(i, i + 3)] ?? '',
  ].join();
}
