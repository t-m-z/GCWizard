// https://www.geocaching.com/geocache/GC975GK_professor-birk
// Piluffme luflorsasesa Florlusasa manpison sonsaflortu SesamkatuMansamsonsonpi lupi sakla arsaklatusa Regsammansasonsamtu seregflorsakarda lufftulu saflortusa Assaklamonflortululufftuar zuluffson Arsasamflapiflakasatu mosamkarkardasa Reglufftumanda

import 'package:gc_wizard/utils/collection_utils.dart';
import 'package:gc_wizard/utils/constants.dart';

const Map<String, String> _POKEMON = {
// http://fbcs.bplaced.net/multi_encoder_decoder.html
  'g': 'ar',
  'v': 'as',
  'j': 'chu',
  't': 'da',
  'c': 'fla',
  'i': 'flor',
  'x': 'ge',
  'h': 'ka',
  'l': 'kar',
  'r': 'kla',
  'd': 'lu',
  'u': 'luff',
  'k': 'man',
  'f': 'me',
  'w': 'mo',
  'b': 'mon',
  'q': 'pa',
  'a': 'pi',
  'p': 'reg',
  'e': 'sa',
  'o': 'sam',
  's': 'se',
  'm': 'son',
  'y': 'tron',
  'n': 'tu',
  'z': 'zu',
  ' ': ' ',
};

String encodePokemon(String plainText) {
  if (plainText.isEmpty) return '';
  String result = '';
  for (int i = 0; i < plainText.length; i++) {
    result += (_POKEMON[plainText[i].toLowerCase()] ?? '');
  }
  return result.toUpperCase();
}

String decodePokemon(String chiffreText) {
  if (chiffreText.isEmpty) return '';

  List<String> result = [];
  chiffreText = chiffreText.toLowerCase().replaceAll(RegExp(r'(\s+)'), ' ');
  chiffreText.split(' ').forEach((element) {
    result.add(_decode(element));
  });
  return result.join(' ').toUpperCase();
}

final Map<String, String> _POKEMON_LETTERS = switchMapKeyValue(_POKEMON);

// There is at most one way to split a word into syllables, but "sam" can be "o" or
// the beginning of "e" and a syllable with "m". So check from the end which rest is readable.
String _decode(String input) {
  if (input.isEmpty) return UNKNOWN_ELEMENT;

  var rest = List<String?>.filled(input.length + 1, null);
  rest[input.length] = '';
  for (int start = input.length - 1; start >= 0; start--) {
    for (int end = start + 2; end <= input.length && end <= start + 4; end++) {
      var letter = _POKEMON_LETTERS[input.substring(start, end)];
      if (letter != null && rest[end] != null) rest[start] = letter + rest[end]!;
    }
  }
  return rest[0] ?? UNKNOWN_ELEMENT;
}
