import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/juno/logic/juno.dart';

void main() {
  group("Juno.encryptJuno:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'expectedOutput' : ''},
      {'input' : 'A:', 'expectedOutput' : '08993'},
      {'input' : '5 TREFF', 'expectedOutput' : '89555 89678 59090'},

      {'input' : 'aeinrs', 'expectedOutput' : '01234 59090'},
      {'input' : 'nord 453', 'expectedOutput' : '38147 38944 45553 33899 09090'},
      {'input' : 'nachricht negativ', 'expectedOutput' : '65966 61390'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, keyOneTimePad: ${elem['keyOneTimePad']}', () {
        var _actual = encryptJuno(elem['input'] as String, elem['keyOneTimePad'] as String?);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Juno.decryptJuno:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'expectedOutput' : ''},
      {'input' : '0899389', 'expectedOutput' : 'A:'},
      {'input' : '0930', 'expectedOutput' : 'A:A'},
      {'input' : '89111 8', 'expectedOutput' : '1□'},
      {'input' : '89123', 'expectedOutput' : '□'},
      {'input' : '8955589678', 'expectedOutput' : '5□K'},
      {'input' : '8955589 6785', 'expectedOutput' : '5TREFF'},
      {'input' : '6785', 'expectedOutput' : 'TREFF'},
      {'input' : '70', 'expectedOutput' : 'Ä'},
      {'input' : '7', 'expectedOutput' : '□'},

      {'expectedOutput' : 'AEINRS..', 'input' : '01234 59090'},
      {'expectedOutput' : 'NORD453...', 'input' : '38147 38944 45553 33899 09090'},
      {'expectedOutput' : 'FINALBEI123456.', 'input' : '74230 79711 28911 12223 33444 55566 68990'},
      {'expectedOutput' : 'FINALBEI123UND456CODE789', 'input' : '74230 79711 28911 12223 33898 73738 94445 55666 89728 17318 97778 88999'},
      {'expectedOutput' : 'NACHRICHTNEGATIV.', 'input' : '65966 61390'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, keyOneTimePad: ${elem['keyOneTimePad']}', () {
        var _actual = decryptJuno(elem['input'] as String, elem['keyOneTimePad'] as String?);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });
}