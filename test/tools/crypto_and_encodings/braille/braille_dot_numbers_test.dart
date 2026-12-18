import "package:flutter_test/flutter_test.dart";
import "package:gc_wizard/tools/crypto_and_encodings/braille/logic/braille.dart";
import "package:gc_wizard/tools/science_and_technology/segment_display/_common/logic/segment_display.dart";


void main() {

  group("BrailleDotNumbers.encrypt", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // empty Input
      {'input' : '', 'language' : BrailleLanguage.SIMPLE , 'expectedOutput' : []},

      // SIMPLE 0-9 a-j A-J
      {'input' : '1234567890', 'language' : BrailleLanguage.SIMPLE , 'expectedOutput' : [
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
      {'input' : 'abcdefghij', 'language' : BrailleLanguage.SIMPLE , 'expectedOutput' : [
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
      {'input' : 'ABCDEFGHIJ', 'language' : BrailleLanguage.SIMPLE , 'expectedOutput' : [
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

      // DEU 0-9 a-j A-J
      {'input' : '1234567890', 'language' : BrailleLanguage.DEU , 'expectedOutput' : [
        ['3', '4', '5', '6'],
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
      {'input' : 'abcdefghij', 'language' : BrailleLanguage.DEU , 'expectedOutput' : [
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
      {'input' : 'ABCDEFGHIJ', 'language' : BrailleLanguage.DEU , 'expectedOutput' : [
        ['4', '5'],
        ['1'],
        ['4', '5'],
        ['1', '2'],
        ['4', '5'],
        ['1', '4'],
        ['4', '5'],
        ['1', '4', '5'],
        ['4', '5'],
        ['1', '5'],
        ['4', '5'],
        ['1', '2', '4'],
        ['4', '5'],
        ['1', '2', '4', '5'],
        ['4', '5'],
        ['1', '2', '5'],
        ['4', '5'],
        ['2', '4'],
        ['4', '5'],
        ['2', '4', '5']
      ]},

      // ENG 0-9 a-j A-J
      {'input' : '1234567890', 'language' : BrailleLanguage.ENG , 'expectedOutput' : [
        ['3', '4', '5', '6'],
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
      {'input' : 'abcdefghij', 'language' : BrailleLanguage.ENG , 'expectedOutput' : [
        ['1'],
        ['1', '2'],
        ['1', '4'],
        ['1', '4', '5'],
        ['1', '5'],
        ['1', '2', '4'],
        ['1', '2', '6'],
        ['2', '4'],
        ['2', '4', '5']
      ]},
      {'input' : 'ABCDEFGHIJ', 'language' : BrailleLanguage.ENG , 'expectedOutput' : [
        ['6'],
        ['1'],
        ['6'],
        ['1', '2'],
        ['6'],
        ['1', '4'],
        ['6'],
        ['1', '4', '5'],
        ['6'],
        ['1', '5'],
        ['6'],
        ['1', '2', '4'],
        ['6'],
        ['1', '2', '4', '5'],
        ['6'],
        ['1', '2', '5'],
        ['6'],
        ['2', '4'],
        ['6'],
        ['2', '4', '5']
      ]},

      // FRA 0-9 a-j A-J
      {'input' : '1234567890', 'language' : BrailleLanguage.FRA , 'expectedOutput' : [
        ['3', '4', '5', '6'],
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
      {'input' : 'abcdefghij', 'language' : BrailleLanguage.FRA , 'expectedOutput' : [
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
      {'input' : 'ABCDEFGHIJ', 'language' : BrailleLanguage.FRA , 'expectedOutput' : [
        ['4', '6'],
        ['1'],
        ['4', '6'],
        ['1', '2'],
        ['4', '6'],
        ['1', '4'],
        ['4', '6'],
        ['1', '4', '5'],
        ['4', '6'],
        ['1', '5'],
        ['4', '6'],
        ['1', '2', '4'],
        ['4', '6'],
        ['1', '2', '4', '5'],
        ['4', '6'],
        ['1', '2', '5'],
        ['4', '6'],
        ['2', '4'],
        ['4', '6'],
        ['2', '4', '5']
      ]},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, language: ${elem['language']}', () {
        Segments _actual = encodeBraille(elem['input'] as String, elem['language'] as BrailleLanguage);
        expect(_actual.displays, elem['expectedOutput']);
      });
    }
  });


}

