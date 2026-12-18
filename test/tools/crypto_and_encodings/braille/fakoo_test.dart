import "package:flutter_test/flutter_test.dart";
import "package:gc_wizard/tools/crypto_and_encodings/braille/logic/fakoo.dart";
import "package:gc_wizard/tools/science_and_technology/segment_display/_common/logic/segment_display.dart";


void main() {

  group("Fakoo.encrypt", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // empty Input
      {'input' : '', 'expectedOutput' : []},

      {'input' : '1234567890', 'expectedOutput' : [
        ['5', '7', '8', '9'],
        ['1', '3', '4', '5', '9'],
        ['1', '3', '4', '5', '6', '8'],
        ['1', '2', '5', '6', '8'],
        ['1', '2', '4', '5', '6', '7'],
        ['1', '2', '3', '5', '6', '8', '9'],
        ['1', '4', '6', '7', '8'],
        ['1', '2', '4', '5', '6', '8', '9'],
        ['1', '2', '4', '5', '7', '8', '9'],
        ['1', '2', '3', '4', '6', '7', '8', '9']
      ]},
      {'input' : 'abcdefghij', 'expectedOutput' : [
        ['2', '3', '5', '6', '9'],
        ['1', '2', '6', '8'],
        ['2', '6', '9'],
        ['2', '3', '4', '5', '6'],
        ['2', '3', '6'],
        ['1', '2', '3', '4'],
        ['1', '3', '4', '5'],
        ['1', '2', '3', '5', '8', '9'],
        ['3', '4'],
        ['3', '6', '7']
      ]},
      {'input' : 'ABCDEFGHIJ', 'expectedOutput' : [
        ['2', '3', '4', '5', '8', '9'],
        ['1', '3', '4', '5', '6', '7', '8', '9'],
        ['2', '4', '6', '7', '9'],
        ['1', '2', '3', '4', '6', '8'],
        ['1', '2', '3', '4', '5', '6', '7', '9'],
        ['1', '2', '3', '4', '5', '7'],
        ['2', '4', '6', '7', '8', '9'],
        ['1', '2', '3', '5', '7', '8', '9'],
        ['3', '4', '5', '6', '9'],
        ['3', '6', '7', '8']
      ]},

    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        Segments _actual = encodeFakoo(elem['input'] as String);
        expect(_actual.displays, elem['expectedOutput']);
      });
    }
  });

  group("Fakoo.decrypt", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // empty Input
      {'input' : null, 'expectedOutput': []},

      {'expectedOutput' : ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'], 'input' :
        ['5789',
        '13459',
        '134568',
        '12568',
        '124567',
        '1235689',
        '14678',
        '1245689',
        '1245789',
        '12346789']
      },
      {'expectedOutput' : ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j'], 'input' : [
        '23569',
        '1268',
        '269',
        '23456',
        '236',
        '1234',
        '1345',
        '123589',
        '34',
        '367']
      },
      {'expectedOutput' : ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'], 'input' : [
        '234589',
        '13456789',
        '24679',
        '123468',
        '12345679',
        '123457',
        '246789',
        '1235789',
        '34569',
        '3678'
      ]},

    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        SegmentsChars _actual = decodeFakoo(elem['input'] as List<String>?, );
        expect(_actual.chars, elem['expectedOutput']);
      });
    }
  });
}

