import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/crypto_postcards/logic/crypto_postcards.dart';

void main() {
  group('CryptoPostcards.encode:', () {
    var testCases = {
      '': '',
      '   ': '',
      'Eta': '1: 8, 1.',
      'magyar': '8 1. 4. 1. 3,',
      'Csak\n szép': '2, 1. 7  7. 2. 9',
      'EI IÜ Áu': '1: 1  1 :1  1· ·1',
      'Ax': '1. X',
      'HALLO': '5 1. 5, 5, 0',
      'oó Ö': '0 0  0,',
    };
    testCases.forEach((input, expected) {
      test('input: $input', () => expect(encodeCryptoPostcards(input), expected));
    });
  });

  group('CryptoPostcards.decode:', () {
    var testCases = {
      '': '',
      '   ': '',
      '1: 8, 1.': 'ETA',
      '1:8,1.': 'ETA',
      '2, 1. 7  7. 2. 9': 'CSAK SZÉP',
      '2, 1. 7\r\n7. 2. 9': 'CSAK SZÉP',
      '1: 1  1 :1  1· ·1': 'EI IÜ ÁU',
      '1. X': 'AX',
      '5 1. 5, 5, 0': 'HALLO',
      '0 0,': 'OÖ',
    };
    testCases.forEach((input, expected) {
      test('input: $input', () => expect(decodeCryptoPostcards(input), expected));
    });
  });

  test('CryptoPostcards: every table entry survives a round trip', () {
    CRYPTO_POSTCARDS.forEach((code, letter) {
      expect(encodeCryptoPostcards(letter), code);
      expect(decodeCryptoPostcards(code), letter);
    });
  });
}
