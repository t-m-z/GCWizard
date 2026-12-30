/// Pokémon-Code: Silben statt Buchstaben.
library;

import '../text/text.dart';

/// http://fbcs.bplaced.net/multi_encoder_decoder.html
const _syllables = {
  'a': 'pi',
  'b': 'mon',
  'c': 'fla',
  'd': 'lu',
  'e': 'sa',
  'f': 'me',
  'g': 'ar',
  'h': 'ka',
  'i': 'flor',
  'j': 'chu',
  'k': 'man',
  'l': 'kar',
  'm': 'son',
  'n': 'tu',
  'o': 'sam',
  'p': 'reg',
  'q': 'pa',
  'r': 'kla',
  's': 'se',
  't': 'da',
  'u': 'luff',
  'v': 'as',
  'w': 'mo',
  'x': 'ge',
  'y': 'tron',
  'z': 'zu',
};

String encodePokemon(String input) =>
    removeAccents(input)
        .toLowerCase()
        .replaceAll(RegExp('[^a-z ]'), '')
        .split('')
        .map((char) => _syllables[char] ?? char)
        .join()
        .toUpperCase();

/// Ein Wort, das sich nicht lesen lässt, ist ein `□`.
String decodePokemon(String input) => input
    .toLowerCase()
    .split(RegExp(r'\s+'))
    .map((word) => _read(word) ?? '□')
    .join(' ')
    .toUpperCase();

final _letters = {
  for (final MapEntry(:key, :value) in _syllables.entries) value: key,
};

/// Zerlegt [word] in Silben. Das geht höchstens auf eine Weise, aber `sam`
/// kann O sein oder der Anfang von E und einer Silbe mit m. Darum wird vom
/// Ende her geprüft, welcher Rest sich lesen lässt.
String? _read(String word) {
  final rest = List<String?>.filled(word.length + 1, null);
  rest[word.length] = '';
  for (var start = word.length - 1; start >= 0; start--) {
    for (var end = start + 2; end <= word.length && end <= start + 4; end++) {
      final letter = _letters[word.substring(start, end)];
      if (letter != null && rest[end] != null) {
        rest[start] = letter + rest[end]!;
      }
    }
  }
  return rest.first;
}
