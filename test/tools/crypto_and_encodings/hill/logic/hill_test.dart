import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/crypto_and_encodings/hill/logic/hill.dart';
import 'package:gc_wizard/utils/complex_return_types.dart';
//https://cs.widener.edu/~yanako/html/courses/Spring23/csci391/quizHillCipher.html
//https://u-next.com/blogs/cyber-security/overview-hill-cipher-encryption-and-decryption-with-examples/
//https://massey.limfinity.com/207/hillcipher.pdf
//https://legacy.cryptool.org/en/cto/hill
void main() {
  group("Hill.encrypt:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'key' : '', 'matrixSize' : 2, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('KeyEmpty', '')},
      {'input' : '', 'key' : 'a', 'matrixSize' : 1, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('MatrixSize', '')},
      {'input' : 'ACTX', 'key' : 'GYBNQKURP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('InvalidFillCharacter', ''), 'fillChar' : 'xx'},
      {'input' : 'ACTX', 'key' : '', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('KeyEmpty', '')},
      {'input' : 'ACTX', 'key' : 'GYBNQKURP', 'matrixSize' : 3, 'alphabet' : '', 'expectedOutput' : StringText('AlphabetEmpty', '')},
      {'input' : 'ACTX', 'key' : 'c', 'matrixSize' : 3, 'alphabet' : 'a', 'expectedOutput' : StringText('KeyEmpty', '')},

      {'input' : '', 'key' : 'hill', 'matrixSize' : 2, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', '')},
      {'input' : '!', 'key' : 'hill', 'matrixSize' : 2, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', '!')},
      {'input' : 'short example', 'key' : 'hill', 'matrixSize' : 2, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'APADJ TFTWLFJ')},
      {'input' : 'short example', 'key' : 'hill', 'matrixSize' : 2, 'alphabet' : 'abcdefghijklmnopqrstuvwxyz', 'expectedOutput' : StringText('', 'APADJ TFTWLFJ')},

      {'input' : 'ACT', 'key' : 'GYBNQKURP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'POH')},
      {'input' : 'ACT', 'key' : 'GYBNQKURP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'POH'), 'fillChar' : ''},
      {'input' : 'GFG', 'key' : 'HILLMAGIC', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('InvalidKeyMatrix', 'SWK')},
      {'input' : 'retreat now', 'key' : 'BACK UP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'DPQRQEV KPQLR')},

      {'input' : 'retreat now', 'key' : 'BACK UP', 'matrixSize' : 4, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('InvalidKeyMatrix', 'RBZTQPT HEJPF')},
      {'input' : 'retreat now', 'key' : 'BACK UPB', 'matrixSize' : 4, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('InvalidKeyMatrix', 'RDUOQVJ XEJLB')},
      {'input' : 'TREFFE KONTAKTPERSON UM DREI UHR IM STADTPARK', 'key' : 'UCBVQLZUOSHMZWXE', 'matrixSize' : 4, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'DPKZWE QFOTUDRZODPXD TJ CZTS FXL DY GSCCDRHNCU')},
      {'input' : 'TREFFE KONTAKTPERSON UM DREI UHR IM STADTPARK', 'key' : 'UCBVQLZUOSHMZWXE', 'matrixSize' : 4, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', 'expectedOutput' : StringText('', 'THMZQG U5EF61PJM33PH VX K3RY 9FF ZK 8SQQHXX7EM')},

      {'input' : 'retreat now!', 'key' : 'BACK UP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'DPQRQEV KPQ!LR')},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']} key: ${elem['key']} matrixSize: ${elem['matrixSize']}', () {
        StringText _actual;
        var _alphabet = buildAlphabet(elem['alphabet'] as String);
        if (elem['fillChar'] == null) {
          _actual = encryptText(elem['input'] as String, elem['key'] as String, elem['matrixSize'] as int, _alphabet);
        } else {
          _actual = encryptText(elem['input'] as String, elem['key'] as String, elem['matrixSize'] as int, _alphabet, elem['fillChar'] as String);
        }
        expect(_actual.text, (elem['expectedOutput'] as StringText).text);
        expect(_actual.value, (elem['expectedOutput'] as StringText).value);
      });
    }
  });

  group("Hill.decrypt:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'key' : '', 'matrixSize' : 2, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('KeyEmpty', '')},
      {'input' : '', 'key' : 'A', 'matrixSize' : 1, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('MatrixSize', '')},
      {'input' : 'SWK', 'key' : 'HILLMAGIC', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('InvalidKeyMatrix', '')},
      {'input' : 'POHX', 'key' : 'GYBNQKURP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('InvalidFillCharacter', ''), 'fillChar' : 'xx'},
      {'input' : 'POHX', 'key' : 'GYBNQKURP', 'matrixSize' : 3, 'alphabet' : '', 'expectedOutput' : StringText('AlphabetEmpty', '')},

      {'input' : '', 'key' : 'hill', 'matrixSize' : 2, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', '')},
      {'input' : '!', 'key' : 'hill', 'matrixSize' : 2, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', '!')},
      {'input' : 'APADJ TFTWLFJ', 'key' : 'hill', 'matrixSize' : 2, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'SHORT EXAMPLE')},
      {'input' : 'APADJ TFTWLFJ', 'key' : 'hill', 'matrixSize' : 2, 'alphabet' : 'abcdefghijklmnopqrstuvwxyz', 'expectedOutput' : StringText('', 'SHORT EXAMPLE')},

      {'input' : 'POH', 'key' : 'GYBNQKURP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'ACT')},
      {'input' : 'POH', 'key' : 'GYBNQKURP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'ACT'), 'fillChar' : ''},
      {'input' : 'SYICHOLER', 'key' : 'alphabet', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'WEARESAFE')},
      {'input' : 'DPQRQEV KPQLR', 'key' : 'BACK UP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'RETREAT NOWXX')},

      {'input' : 'DPKZWE QFOTUDRZODPXD TJ CZTS FXL DY GSCCDRHNCU', 'key' : 'UCBVQLZUOSHMZWXE', 'matrixSize' : 4, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'TREFFE KONTAKTPERSON UM DREI UHR IM STADTPARKX')},
      {'input' : 'THMZQG U5EF61PJM33PH VX K3RY 9FF ZK 8SQQHXX7EM', 'key' : 'UCBVQLZUOSHMZWXE', 'matrixSize' : 4, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', 'expectedOutput' : StringText('', 'TREFFE KONTAKTPERSON UM DREI UHR IM STADTPARKX')},

      {'input' : 'DPQRQEV KPQ!LR', 'key' : 'BACK UP', 'matrixSize' : 3, 'alphabet' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'expectedOutput' : StringText('', 'RETREAT NOW!XX')},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']} key: ${elem['key']} matrixSize: ${elem['matrixSize']}', () {
        StringText _actual;
        var _alphabet = buildAlphabet(elem['alphabet'] as String);
        if (elem['fillChar'] == null) {
          _actual = decryptText(elem['input'] as String, elem['key'] as String, elem['matrixSize'] as int, _alphabet);
        } else {
          _actual = decryptText(elem['input'] as String, elem['key'] as String, elem['matrixSize'] as int, _alphabet, elem['fillChar'] as String);
        }

        expect(_actual.text, (elem['expectedOutput'] as StringText).text);
        expect(_actual.value, (elem['expectedOutput'] as StringText).value);
      });
    }
  });

  group("Hill.roundTrip:", () {
    const alphabetWithUmlauts = 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ';

    test('alphabet with a prime number of characters', () {
      var _alphabet = buildAlphabet(alphabetWithUmlauts);
      var encrypted = encryptText('Grüße vom Final!', 'HILL', 2, _alphabet);
      expect(encrypted.text, '');
      expect(decryptText(encrypted.value, 'HILL', 2, _alphabet).value, 'GRÜßE VOM FINAL!');
    });

    test('characters after the last letter', () {
      var _alphabet = buildAlphabet('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
      expect(encryptText('ACT 52!', 'GYBNQKURP', 3, _alphabet).value, 'POH 52!');
      expect(decryptText('POH 52!', 'GYBNQKURP', 3, _alphabet).value, 'ACT 52!');
    });

    for (int size = 2; size <= 10; size++) {
      for (var characters in ['ABCDEFGHIJKLMNOPQRSTUVWXYZ', alphabetWithUmlauts, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789']) {
        test('generated keys, size: $size, alphabet: $characters', () {
          var _alphabet = buildAlphabet(characters);
          for (int i = 0; i < 20; i++) {
            var key = generateValidKey(size, _alphabet);
            expect(key.length, size * size);
            var input = 'THEQUICKBROWNFOXJUMPSOVERALAZYDOGSTREET'.padRight(40, 'X');
            var encrypted = encryptText(input, key, size, _alphabet);
            expect(encrypted.text, '');
            expect(decryptText(encrypted.value, key, size, _alphabet).value.substring(0, 40), input);
          }
        });
      }
    }
  });
}
