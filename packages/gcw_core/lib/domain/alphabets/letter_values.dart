/// Buchstabenwerte mit eigenem Alphabet (ARC-027, STATE-029).
library;

import '../../src/result.dart';

/// Zeichen oder Zeichenfolge (`SCH`) → ein Wert oder mehrere (`Ä` → 1, 5).
typedef LetterValues = Map<String, List<int>>;

/// Liest ein eigenes Alphabet aus dem Feld [field]: je Zeile `A = 1`, `SCH = 5`
/// oder `Ä = 1, 5`. Ein Text ohne `=` und `:` ist eine Reihe von Buchstaben mit
/// den Werten 1, 2, 3 …
Result<LetterValues> parseLetterValues(String text, String field) {
  AppException error(String code, [String? line]) =>
      AppException(code, fields: {'field': field, 'line': ?line});
  if (text.trim().isEmpty) return Err(error('error_field_missing'));
  final result = <String, List<int>>{};
  if (!text.contains(RegExp('[=:]'))) {
    for (final rune in text.runes) {
      final letter = _upper(String.fromCharCode(rune));
      if (letter.trim().isEmpty) continue;
      if (result.containsKey(letter)) {
        return Err(error('error_letter_twice', letter));
      }
      result[letter] = [result.length + 1];
    }
    return Ok(result);
  }
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final match = RegExp(r'^(\S.*?)\s*[=:]\s*(\d{1,9}(?:\s*[,+]\s*\d{1,9})*)$')
        .firstMatch(line);
    if (match == null) return Err(error('error_letter_syntax', line));
    final letter = _upper(match[1]!);
    if (result.containsKey(letter)) {
      return Err(error('error_letter_twice', letter));
    }
    result[letter] = [
      for (final value in match[2]!.split(RegExp('[,+]'))) int.parse(value),
    ];
  }
  return Ok(result);
}

/// Werte aller Zeichen von [text]; die längste passende Zeichenfolge zählt.
/// `skipped` sind Zeichen ohne Wert, Leerzeichen und Umbrüche ausgenommen.
({List<int> values, int skipped}) valuesOfText(
  String text,
  LetterValues alphabet, {
  bool caseSensitive = false,
}) {
  final longest = alphabet.keys.fold(
    1,
    (length, key) => key.length > length ? key.length : length,
  );
  final upper = caseSensitive ? text : _upper(text);
  final values = <int>[];
  var skipped = 0;
  var i = 0;
  while (i < upper.length) {
    var length = upper.length - i < longest ? upper.length - i : longest;
    while (length > 0 &&
        !alphabet.containsKey(upper.substring(i, i + length))) {
      length--;
    }
    if (length > 0) {
      values.addAll(alphabet[upper.substring(i, i + length)]!);
      i += length;
      continue;
    }
    // Ein Emoji belegt zwei Stellen, ist aber ein Zeichen.
    final rune = upper.substring(i).runes.first;
    if (String.fromCharCode(rune).trim().isNotEmpty) skipped++;
    i += rune > 0xFFFF ? 2 : 1;
  }
  return (values: values, skipped: skipped);
}

/// Großschreibung, bei der `ß` bleibt: `toUpperCase` macht daraus je nach
/// Plattform `SS`. Das große `ẞ` zählt wie `ß`.
String _upper(String text) =>
    text.replaceAll('ẞ', 'ß').split('ß').map((s) => s.toUpperCase()).join('ß');
