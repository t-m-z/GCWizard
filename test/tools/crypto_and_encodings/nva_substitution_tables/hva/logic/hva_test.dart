import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/hva/logic/hva.dart';

void main() {
  group("HVA.encryptHVA1950:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'expectedOutput' : ''},
      {'input' : '5 treff', 'expectedOutput' : '35555 35363 83838'},

      {'input' : 'rinste', 'expectedOutput' : '10265 83838'},
      {'input' : 'bericht bestätigen treff nord 456 ost 123', 'expectedOutput' : '92453 62491 98354 44555 66635 49653 51112 22333'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, keyOneTimePad: ${elem['keyOneTimePad']}', () {
        var _actual = encryptHVA(elem['input'] as String, elem['keyOneTimePad'] as String?, true);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("HVA.encryptHVA1970:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'expectedOutput' : ''},
      {'input' : '1-A', 'expectedOutput' : '38111 38348'},

      {'input' : 'seaitn', 'expectedOutput' : '79825 43232'},
      {'input' : 'bericht bestätigen treff nord 456 ost 123', 'expectedOutput' : '14135 17966 66401 17643 84445 55666 38017 53811 12223 33383 23232'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, keyOneTimePad: ${elem['keyOneTimePad']}', () {
        var _actual = encryptHVA(elem['input'] as String, elem['keyOneTimePad'] as String?, false);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("HVA.decryptHVA1950:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'expectedOutput' : ''},
      {'input' : '3512', 'expectedOutput' : '□'},
      {'input' : '351112', 'expectedOutput' : '1□'},
      {'input' : '8', 'expectedOutput' : 'E'},
      {'input' : '4', 'expectedOutput' : '□'},

      {'expectedOutput' : 'RINSTE..', 'input' : '10265 83838'},
      {'expectedOutput': 'FINALBEI123UND456.', 'input': '94029 14696 80351 11222 33335 75298 35444 55566 63538'},
      {'expectedOutput' : 'BERICHTBESTÄTIGENTREFFNORD456OST123', 'input' : '92453 62491 98354 44555 66635 49653 51112 22333'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, keyOneTimePad: ${elem['keyOneTimePad']}', () {
        var _actual = decryptHVA(elem['input'] as String, elem['keyOneTimePad'] as String?, true);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("HVA.decryptHVA19/0:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'expectedOutput' : ''},
      {'input' : '38111 38348', 'expectedOutput' : '1-A'},
      {'input' : '34', 'expectedOutput' : '-'},
      {'input' : '3', 'expectedOutput' : '□'},
      {'input' : '38111 1', 'expectedOutput' : '1□'},

      {'expectedOutput' : 'SEAITN..', 'input' : '79825 43232'},
      {'expectedOutput' : 'BERICHTBESTÄTIGENTREFFNORD456OST123...', 'input' : '14135 17966 66401 17643 84445 55666 38017 53811 12223 33383 23232'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, keyOneTimePad: ${elem['keyOneTimePad']}', () {
        var _actual = decryptHVA(elem['input'] as String, elem['keyOneTimePad'] as String?, false);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });
}