import "package:flutter_test/flutter_test.dart";
import "package:gc_wizard/tools/crypto_and_encodings/braille/logic/braille.dart";
import "package:gc_wizard/tools/science_and_technology/segment_display/_common/logic/segment_display.dart";


void main() {

  group("BrailleEuro.encrypt", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // empty Input
      {'input' : '', 'language' : BrailleLanguage.EUR , 'expectedOutput' : []},

      // EUR 0-9 a-j A-J
      {'input' : '1234567890', 'language' : BrailleLanguage.EUR , 'expectedOutput' : [
        ['1', '6'],
        ['1', '2', '6'],
        ['1', '4', '6'],
        ['1', '4', '5', '6'],
        ['1', '5', '6'],
        ['1', '2', '4', '6'],
        ['1', '2', '4', '5', '6'],
        ['1', '2', '5', '6'],
        ['2', '4', '6'],
        ['3', '4', '6']
      ]},
      {'input' : 'abcdefghij', 'language' : BrailleLanguage.EUR , 'expectedOutput' : [
        ['1'],
        ['1', '2'],
        ['1', '4'],
        ['1', '4', '5'],
        ['1', '5'],
        ['1', '2', '4'],
        ['1', '2', '4', '5'],
        ['1', '2', '5'],
        ['2', '4'],
        ['2', '4', '5']
      ]},
      {'input' : 'ABCDEFGHIJ', 'language' : BrailleLanguage.EUR , 'expectedOutput' : [
        ['1', '7'],
        ['1', '2', '7'],
        ['1', '4', '7'],
        ['1', '4', '5', '7'],
        ['1', '5', '7'],
        ['1', '2', '4', '7'],
        ['1', '2', '4', '5', '7'],
        ['1', '2', '5', '7'],
        ['2', '4', '7'],
        ['2', '4', '5', '7']
      ]},

    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, language: ${elem['language']}', () {
        Segments _actual = encodeBraille(elem['input'] as String, elem['language'] as BrailleLanguage);
        expect(_actual.displays, elem['expectedOutput']);
      });
    }
  });

  group("BrailleEuro.decrypt", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // empty Input
      {'input' : [''], 'language': BrailleLanguage.EUR, 'expectedOutput': [' ']},

      // EUR 0-9 a-j A-J
      {'expectedOutput' : ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'], 'language' : BrailleLanguage.EUR , 'input' : [
        '16',
        '126',
        '146',
        '1456',
        '156',
        '1246',
        '12456',
        '1256',
        '246',
        '346'
      ]},
      {'expectedOutput' : ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j'], 'language' : BrailleLanguage.EUR , 'input' : [
        '1',
        '12',
        '14',
        '145',
        '15',
        '124',
        '1245',
        '125',
        '24',
        '245'
      ]},
      {'expectedOutput' : ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'], 'language' : BrailleLanguage.EUR , 'input' : [
        '17',
        '127',
        '147',
        '1457',
        '157',
        '1247',
        '12457',
        '1257',
        '247',
        '2457'
      ]},

    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, language: ${elem['language']}', () {
        SegmentsChars _actual = decodeBraille(elem['input'] as List<String>?, elem['language'] as BrailleLanguage, true);
        expect(_actual.chars, elem['expectedOutput']);
      });
    }
  });
}

