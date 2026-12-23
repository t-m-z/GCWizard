import 'package:gc_wizard/utils/collection_utils.dart';

const Map<String, String> CRYPTO_POSTCARDS = {
  '1:': 'E',
  '8,': 'T',
  '1.': 'A',
  '0': 'O',
  '8': 'M',
  '3,': 'R',
  '3': 'D',
  '6,': 'N',
  '7': 'K',
  '5,': 'L',
  '7,': 'S',
  '1·': 'Á',
  '1': 'I',
  '2.': 'É',
  '5': 'H',
  '3.': 'V',
  '4.': 'GY',
  '7.': 'SZ',
  '1,': 'B',
  '4,': 'G',
  '0,': 'Ö',
  '9': 'P',
  '·1': 'U',
  '4': 'F',
  '6': 'J',
  '9,': 'Z',
  '2,': 'CS',
  '6.': 'NY',
  '5.': 'LY',
  '2': 'C',
  ':1': 'Ü',
  '8.': 'TY',
  '9.': 'ZS',
};

// Longer patterns come first, e.g. 'GY' before 'G' and '1:' before '1'
RegExp _longestFirstPattern(Iterable<String> patterns) {
  var sorted = patterns.toList()..sort((a, b) => b.length.compareTo(a.length));
  return RegExp(sorted.map(RegExp.escape).join('|') + r'|.', unicode: true);
}

// '0' stands for both O and Ó; it is decoded as O
final Map<String, String> _LETTER_TO_CODE = {...switchMapKeyValue(CRYPTO_POSTCARDS), 'Ó': '0'};
final RegExp _LETTER_PATTERN = _longestFirstPattern(_LETTER_TO_CODE.keys);
final RegExp _CODE_PATTERN = _longestFirstPattern(CRYPTO_POSTCARDS.keys);

/// Codes are separated by one space, words by two spaces. The separator is necessary because
/// joined codes are ambiguous, e.g. '1:1' could be '1:' + '1' (EI) or '1' + ':1' (IÜ).
/// Characters without a code remain unchanged.
String encodeCryptoPostcards(String plainText) {
  return plainText
      .trim()
      .toUpperCase()
      .split(RegExp(r'\s+'))
      .map((word) => _LETTER_PATTERN.allMatches(word).map((match) => _LETTER_TO_CODE[match[0]] ?? match[0]!).join(' '))
      .join('  ');
}

/// A single space separates codes; two or more whitespaces or a line break separate words.
/// Codes without separators are read from left to right, the longest matching code wins.
/// Unknown characters remain unchanged.
String decodeCryptoPostcards(String chiffreText) {
  return chiffreText
      .trim()
      .split(RegExp(r'\s{2,}|[\r\n]'))
      .map((word) => word
          .split(RegExp(r'\s'))
          .expand((codes) => _CODE_PATTERN.allMatches(codes))
          .map((match) => CRYPTO_POSTCARDS[match[0]] ?? match[0]!)
          .join())
      .join(' ');
}
