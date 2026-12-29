/// Nadeltelegraphen: Text in Codes und zurück.
library;

import 'codes.dart';

const _oneNeedle = 'wheatstone_cooke_one', _twoNeedles = 'wheatstone_cooke_two';

/// Zeichen ohne Code ergeben einen leeren Code: Eine Wortlücke ist so an zwei
/// Leerzeichen zu sehen.
String encodeTelegraph(String text, String member) {
  final codes = telegraphCodes[member]!;
  final out = <String>[];
  var letters = true;
  for (final char in text.toUpperCase().split('')) {
    var key = char;
    if (member == _oneNeedle) {
      final letter = numeralLetters[char];
      if (letters != (letter == null)) {
        letters = letter == null;
        out.add(letters ? lettersCode : numeralsCode);
      }
      key = letter ?? char;
    }
    out.add(codes[key] ?? '');
  }
  return out.join(' ');
}

/// Unbekannte Codes fallen weg.
String decodeTelegraph(String text, String member) {
  final chars = {
    for (final MapEntry(:key, :value) in telegraphCodes[member]!.entries)
      value: key,
  };
  final numerals = {
    for (final MapEntry(:key, :value) in numeralLetters.entries) value: key,
  };
  final out = StringBuffer();
  var letters = true;
  for (final code in _split(text.toLowerCase(), member)) {
    if (member == _oneNeedle && (code == lettersCode || code == numeralsCode)) {
      letters = code == lettersCode;
      continue;
    }
    final char = chars[code];
    out.write((letters ? char : numerals[char]) ?? '');
  }
  return out.toString();
}

/// Mit zwei Nadeln steht jeder Code in Klammern und enthält ein Leerzeichen.
Iterable<String> _split(String text, String member) => member == _twoNeedles
    ? RegExp(r'\[\s*([^\]\s]+)\s+([^\]\s]+)\s*\]')
          .allMatches(text)
          .map((m) => '[${m[1]} ${m[2]}]')
    : text.split(RegExp(r'\s+'));
