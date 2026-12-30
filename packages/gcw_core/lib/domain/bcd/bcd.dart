/// BCD-Codes: Ziffer ↔ Folge aus Nullen und Einsen. Tabellen aus der alten App,
/// dort nach den Artikeln der deutschen Wikipedia, itwissen.info und ahok.de.
library;

/// Mitglied → Codes der Ziffern 0 bis 9. Alle Codes eines Mitglieds sind gleich
/// lang und verschieden.
const _codes = {
  'original':
      '0000 0001 0010 0011 0100 '
      '0101 0110 0111 1000 1001',
  'aiken':
      '0000 0001 0010 0011 0100 '
      '1011 1100 1101 1110 1111',
  'glixon':
      '0000 0001 0011 0010 0110 '
      '0111 0101 0100 1100 1000',
  'gray':
      '0000 0001 0011 0010 0110 '
      '0111 0101 0100 1100 1101',
  'grayexcess':
      '0010 0110 0111 0100 0101 '
      '1101 1100 1110 1111 1011',
  'libawcraig':
      '00000 00001 00011 00111 01111 '
      '11111 11110 11100 11000 10000',
  'obrien':
      '0001 0011 0010 0110 0100 '
      '1100 1110 1010 1011 1001',
  'petherick':
      '0101 0001 0011 0010 0110 '
      '1110 1010 1011 1001 1101',
  'stibitz':
      '0011 0100 0101 0110 0111 '
      '1000 1001 1010 1011 1100',
  'tompkins':
      '0010 0011 0111 0101 0100 '
      '1100 1101 1001 1011 1010',
  'hamming':
      '0000000 0000111 0011001 0011110 0101010 '
      '0101101 0110011 0110100 1001011 1001100',
  'biquinary':
      '1000001 1000010 1000100 1001000 1010000 '
      '0100001 0100010 0100100 0101000 0110000',
  'one_of_ten':
      '0000000001 0000000010 0000000100 0000001000 0000010000 '
      '0000100000 0001000000 0010000000 0100000000 1000000000',
  'two_of_five':
      '00011 00101 00110 01001 01010 '
      '01100 10001 10010 10100 11000',
  'two_of_five_planet':
      '00111 11100 11010 11001 10110 '
      '10101 10011 01110 01101 01011',
  'two_of_five_postnet':
      '11000 00011 00101 00110 01001 '
      '01010 01100 10001 10010 10100',
};

/// Ziffern → Codes, durch Leerzeichen getrennt. Andere Zeichen entfallen.
String encodeBcd(String input, String member) {
  final codes = _codes[member]!.split(' ');
  return [
    for (final digit in RegExp('[0-9]').allMatches(input))
      codes[int.parse(digit[0]!)],
  ].join(' ');
}

/// Nullen und Einsen → Ziffern. Leerzeichen und andere Zeichen zählen nicht;
/// Codes, die es nicht gibt, und ein unvollständiger am Ende entfallen.
String decodeBcd(String input, String member) {
  final codes = _codes[member]!.split(' ');
  final width = codes.first.length;
  final bits = input.replaceAll(RegExp('[^01]'), '');
  return [
    for (var i = 0; i + width <= bits.length; i += width)
      if (codes.indexOf(bits.substring(i, i + width)) case final digit
          when digit >= 0)
        digit,
  ].join();
}
