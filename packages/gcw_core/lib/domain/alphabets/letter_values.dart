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

/// Ein Stück eines Textes: ein Buchstabe des Alphabets mit seinen Werten oder
/// ein Zeichen, das nicht darin steht (`values` ist `null`).
typedef LetterPart = ({String text, List<int>? values});

const _digits = '0123456789';

/// Zerlegt [text]; die längste passende Zeichenfolge zählt. Ziffern, die nicht
/// im Alphabet stehen, zählen mit ihrem Zahlenwert.
List<LetterPart> letterParts(
  String text,
  LetterValues alphabet, {
  bool caseSensitive = false,
}) {
  final longest = alphabet.keys.fold(
    1,
    (length, key) => key.length > length ? key.length : length,
  );
  final upper = caseSensitive ? text : _upper(text);
  final parts = <LetterPart>[];
  var i = 0;
  while (i < upper.length) {
    var length = upper.length - i < longest ? upper.length - i : longest;
    while (length > 0 &&
        !alphabet.containsKey(upper.substring(i, i + length))) {
      length--;
    }
    if (length > 0) {
      final letter = upper.substring(i, i + length);
      parts.add((text: letter, values: alphabet[letter]));
      i += length;
      continue;
    }
    // Ein Emoji belegt zwei Stellen, ist aber ein Zeichen.
    final char = String.fromCharCode(upper.substring(i).runes.first);
    final digit = _digits.indexOf(char);
    parts.add((text: char, values: digit < 0 ? null : [digit]));
    i += char.length;
  }
  return parts;
}

/// Zählt [offset] zu jedem Wert dazu; mit [reverse] bekommt der letzte
/// Buchstabe die Werte des ersten und umgekehrt.
LetterValues adjustLetterValues(
  LetterValues alphabet, {
  int offset = 0,
  bool reverse = false,
}) {
  final letters = alphabet.keys.toList();
  final values = [
    for (final list in alphabet.values)
      [for (final value in list) value + offset],
  ];
  return {
    for (final (i, letter)
        in (reverse ? letters.reversed.toList() : letters).indexed)
      letter: values[i],
  };
}

/// Alle Zahlen in [text]. Ein Minus ist nur dann ein Vorzeichen, wenn das
/// Alphabet negative Werte hat und keine Ziffer davorsteht: `8-5-12` sind drei
/// Zahlen. Zu große Zahlen sind `null`.
List<int?> numbersIn(String text, LetterValues alphabet) {
  final signed = alphabet.values.any((list) => list.any((v) => v < 0));
  return [
    for (final match in RegExp(
      signed ? r'(?<![0-9])-?[0-9]+|[0-9]+' : '[0-9]+',
    ).allMatches(text))
      if (match[0]! case final digits)
        digits.length > 15 ? null : int.parse(digits),
  ];
}

/// Der erste Buchstabe mit genau dem Wert [value], sonst `null`.
String? letterOfValue(int? value, LetterValues alphabet) {
  for (final MapEntry(:key, value: list) in alphabet.entries) {
    if (list.length == 1 && list.first == value) return key;
  }
  return null;
}

/// Großschreibung, bei der `ß` bleibt: `toUpperCase` macht daraus je nach
/// Plattform `SS`. Das große `ẞ` zählt wie `ß`.
String _upper(String text) =>
    text.replaceAll('ẞ', 'ß').split('ß').map((s) => s.toUpperCase()).join('ß');
