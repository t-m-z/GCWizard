import "package:flutter_test/flutter_test.dart";
import "package:gc_wizard/tools/crypto_and_encodings/braille/logic/braille.dart";
import "package:gc_wizard/tools/science_and_technology/segment_display/_common/logic/segment_display.dart";


void main() {

  group("Braille.encrypt", () {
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

  group("Braille.decrypt", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // empty Input
      {'expectedOutput' : [' '], 'language' : BrailleLanguage.BASIC , 'input' : [' '], 'letters' : true},

      // SIMPLE 0-9 a-j A-J
      {'expectedOutput' : ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'], 'language' : BrailleLanguage.BASIC, 'letters' : false , 'input' : [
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
      {'expectedOutput' : ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j'], 'language' : BrailleLanguage.BASIC, 'letters' : true , 'input' : [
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

      // DEU 0-9 a-j A-J
      {'expectedOutput' : ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'], 'language' : BrailleLanguage.DEU, 'letters' : false , 'input' : [
        '3456',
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
      {'expectedOutput' : ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j'], 'language' : BrailleLanguage.DEU, 'letters' : true , 'input' : [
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
      {'expectedOutput' : ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'], 'language' : BrailleLanguage.DEU, 'letters' : true , 'input' : [
        '45',
        '1',
        '45',
        '12',
        '45',
        '14',
        '45',
        '145',
        '45',
        '15',
        '45',
        '124',
        '45',
        '1245',
        '45',
        '125',
        '45',
        '24',
        '45',
        '245'
      ]},

      // ENG 0-9 a-j A-J
      {'expectedOutput' : ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'], 'language' : BrailleLanguage.ENG, 'letters' : true , 'input' : [
        '3456',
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
      {'expectedOutput' : ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j'], 'language' : BrailleLanguage.ENG, 'letters' : true , 'input' : [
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
      {'expectedOutput' : ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'], 'language' : BrailleLanguage.ENG, 'letters' : false , 'input' : [
        '6',
        '1',
        '6',
        '12',
        '6',
        '14',
        '6',
        '145',
        '6',
        '15',
        '6',
        '124',
        '6',
        '1245',
        '6',
        '125',
        '6',
        '24',
        '6',
        '245'
      ]},

      // FRA 0-9 a-j A-J
      {'expectedOutput' : ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'], 'language' : BrailleLanguage.FRA, 'letters' : true , 'input' : [
        '3456',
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
      {'expectedOutput' : ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j'], 'language' : BrailleLanguage.FRA, 'letters' : true , 'input' : [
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
      {'expectedOutput' : ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'], 'language' : BrailleLanguage.FRA, 'letters' : true , 'input' : [
        '46',
        '1',
        '46',
        '12',
        '46',
        '14',
        '46',
        '145',
        '46',
        '15',
        '46',
        '124',
        '46',
        '1245',
        '46',
        '125',
        '46',
        '24',
        '46',
        '245'
      ]},


    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, language: ${elem['language']}', () {
        SegmentsChars _actual = decodeBraille(elem['input'] as List<String>?, elem['language'] as BrailleLanguage, elem['letters'] as bool);
        expect(_actual.chars, elem['expectedOutput']);
      });
    }
  });
}
