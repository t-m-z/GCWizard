/// Codes aus Strichen, bei denen der Nutzer die Striche durch eigene Zeichen
/// ersetzen kann (TomTom, Slash & Pipe).
library;

import '../substitution/substitution.dart';
import '../text/text.dart';

/// Schreibt [text] mit [codes], Buchstaben durch Leerzeichen getrennt. Zeichen
/// ohne Code fallen weg. [signs] ersetzt die Striche.
String encodeStrokes(
  String text,
  Map<String, String> codes,
  Map<String, String> signs,
) => [
  for (final char in removeAccents(text).toUpperCase().split(''))
    if (codes[char] case final code?) substitution(code, signs),
].join(' ');

/// Liest [text]. Unbekannte Gruppen werden `□`.
String decodeStrokes(
  String text,
  Map<String, String> codes,
  Map<String, String> signs,
) {
  final strokes = substitution(text, {
    for (final MapEntry(:key, :value) in signs.entries) value: key,
  });
  final letters = {
    for (final MapEntry(:key, :value) in codes.entries) value: key,
  };
  final group = RegExp('[${signs.keys.map(RegExp.escape).join()}]+');
  return [
    for (final match in group.allMatches(strokes)) letters[match[0]] ?? '□',
  ].join();
}

/// Sind die eigenen Zeichen brauchbar, also nicht leer und verschieden?
bool validStrokeSigns(Iterable<String> signs) =>
    !signs.contains('') && signs.toSet().length == signs.length;
