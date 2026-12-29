/// Navajo-Code: Buchstaben und militärische Begriffe als Navajo-Wörter.
library;

import '../randomizer/seeded_random.dart';
import '../text/text.dart';
import 'navajo_dictionary.dart';

/// Begriff ohne Leerzeichen und Punkte: `LT. COLONEL` → `LTCOLONEL`.
String _compact(String term) => term.replaceAll(RegExp('[ .]'), '');

/// Begriffe zum Verschlüsseln. Bei zwei Navajo-Wörtern gilt das letzte.
final _codeOf = {
  for (final (term, code) in navajoDictionary) _compact(term): code,
};

/// Begriffe aus mehreren Wörtern.
final _phrases = {
  for (final (term, _) in navajoDictionary)
    if (term.contains(' ')) term.replaceAll('.', ''),
};

/// Alle Bedeutungen eines Navajo-Worts, Buchstaben zuerst.
final Map<String, List<String>> _letters = {
  for (final MapEntry(:key, :value) in navajoAlphabet.entries)
    for (final code in value) code: [key],
};
final Map<String, List<String>> _terms = () {
  final terms = <String, List<String>>{};
  for (final (term, code) in navajoDictionary) {
    (terms[code] ??= [?_letters[code]?.first]).add(term);
  }
  return terms;
}();

/// Verschlüsselt [text]: ein Leerzeichen zwischen Zeichen, zwei zwischen
/// Wörtern. Zeichen ohne Navajo-Wort bleiben stehen.
String encodeNavajo(String text, {required bool words, required int seed}) {
  final random = SeededRandom(seed);
  final tokens = removeAccents(text)
      .toUpperCase()
      .split(RegExp(r'\s+'))
      .where((token) => token.isNotEmpty)
      .toList();
  final result = <String>[];
  for (var i = 0; i < tokens.length; i++) {
    if (words) {
      // Erst Begriffe aus zwei Wörtern, dann das einzelne Wort.
      String? code;
      var rest = '';
      for (final length in [2, 1]) {
        if (i + length > tokens.length) continue;
        final parts = tokens.sublist(i, i + length).join(' ');
        // Ein Punkt gehört zum Begriff (`LT. COLONEL`) oder zum Satz.
        final match = RegExp(r'^(.*?)([.,;:!?]*)$').firstMatch(parts)!;
        final term = match[1]!.replaceAll('.', '');
        if (length > 1 && !_phrases.contains(term)) continue;
        code = _codeOf[_compact(term)];
        if (code == null) continue;
        rest = match[2]!;
        if (term.endsWith(' GEN') && rest.startsWith('.')) {
          rest = rest.substring(1);
        }
        i += length - 1;
        break;
      }
      if (code != null) {
        result.add([code, ...rest.split('')].join(' '));
        continue;
      }
    }
    result.add(
      [
        for (final char in tokens[i].split(''))
          if (navajoAlphabet[char] case final codes?)
            codes[random.nextInt(codes.length)]
          else
            char,
      ].join(' '),
    );
  }
  return result.join('  ');
}

/// Liest Navajo-Code. Unbekannte Wörter werden `□`.
///
/// `ambiguous` nennt die benutzten Wörter mit mehreren Bedeutungen.
({String text, Map<String, List<String>> ambiguous}) decodeNavajo(
  String input, {
  required bool words,
}) {
  // Zwei Schreibweisen der alten App mit Leerzeichen im Wort.
  final code = input
      .trim()
      .toUpperCase()
      .replaceAll('GAH-TSO BIG', 'GAH-TSO')
      .replaceAll('BILH-LA DI', 'BILH-LA-DI');
  final text = StringBuffer();
  final ambiguous = <String, List<String>>{};
  // Steht vor dem nächsten Teil ein Leerzeichen?
  var gap = false;
  for (final match in RegExp(
    r'[.,;:!?]|\s*\n\s*|\s{2,}|\s|[^\s.,;:!?]+',
  ).allMatches(code)) {
    final part = match[0]!;
    if (part.trim().isEmpty) {
      if (part.length > 1 || part == '\n') gap = true;
      continue;
    }
    if ('.,;:!?'.contains(part)) {
      text.write(part);
      continue;
    }
    final meanings = (words ? _terms[part] : null) ?? _letters[part];
    final meaning = meanings?.first ?? '□';
    final isTerm = meaning.length > 1;
    if ((gap || isTerm) && text.isNotEmpty) text.write(' ');
    text.write(meaning);
    gap = isTerm;
    if (meanings != null && meanings.length > 1) ambiguous[part] = meanings;
  }
  return (text: '$text', ambiguous: ambiguous);
}
