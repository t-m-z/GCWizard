import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/games/scrabble/logic/scrabble.dart';
import 'package:gc_wizard/tools/games/scrabble/logic/scrabble_sets.dart';

void main() {
  group("Scrabble.textToLetterValues:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : []},
      {'input' : ' ', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [0]},

      {'input' : 't', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [4]},
      {'input' : 'tl', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [4,3]},
      {'input' : 'tlh', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [8]},
      {'input' : 'tlht', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [8,4]},
      {'input' : 'tlhtl', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [8,4,3]},
      {'input' : 'tlhtlh', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [8,8]},
      {'input' : 'm', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2]},
      {'input' : 'mt', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,4]},
      {'input' : 'mtl', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,4,3]},
      {'input' : 'mtlh', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,8]},
      {'input' : 'mtlhm', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,8,2]},
      {'input' : 'mtlhmt', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,8,2,4]},
      {'input' : 'mtlhmtl', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,8,2,4,3]},
      {'input' : 'mtlhmtlh', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,8,2,8]},
      {'input' : 'mg', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,null]},
      {'input' : 'mgh', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,3]},
      {'input' : 'mght', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,3,4]},
      {'input' : 'mghtl', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,3,4,3]},
      {'input' : 'mghtlh', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,3,8]},
      {'input' : 'mghtlhg', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,3,8,null]},
      {'input' : 'mghtlhgh', 'scrabbleVersion': scrabbleID_KLINGON, 'expectedOutput' : [2,3,8,3]},

      {'input' : 'A', 'scrabbleVersion': scrabbleID_D_Gender, 'expectedOutput' : [1]},
      {'input' : 'A*', 'scrabbleVersion': scrabbleID_D_Gender, 'expectedOutput' : [1, null]},
      {'input' : 'A*I', 'scrabbleVersion': scrabbleID_D_Gender, 'expectedOutput' : [1, null, 1]},
      {'input' : 'A*IN', 'scrabbleVersion': scrabbleID_D_Gender, 'expectedOutput' : [1, 10]},
      {'input' : 'A*INA', 'scrabbleVersion': scrabbleID_D_Gender, 'expectedOutput' : [1, 10, 1]},
      {'input' : 'A*IN*', 'scrabbleVersion': scrabbleID_D_Gender, 'expectedOutput' : [1, 10, null]},
      {'input' : 'A*IN*I', 'scrabbleVersion': scrabbleID_D_Gender, 'expectedOutput' : [1, 10, null, 1]},
      {'input' : 'A*IN*IN', 'scrabbleVersion': scrabbleID_D_Gender, 'expectedOutput' : [1, 10, 10]},

    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, scrabbleVersion: ${elem['scrabbleVersion']}', () {
        var _actual = scrabbleTextToLetterValues(elem['input'] as String, elem['scrabbleVersion'] as String);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  // https://en.wikipedia.org/wiki/Scrabble_letter_distributions
  group("Scrabble.sets:", () {
    test('values', () {
      expect(scrabbleTextToLetterValues('BC', scrabbleID_F), [3, 3]);
      expect(scrabbleTextToLetterValues('G', scrabbleID_D55_87), [2]);
      expect(scrabbleTextToLetterValues('\u00C4\u00D6', scrabbleID_SWE), [3, 4]);
      expect(scrabbleTextToLetterValues('W', scrabbleID_FIN), [8]);
    });

    var numberTiles = {
      scrabbleID_EN: 100,
      scrabbleID_ENSuperScrabble: 200,
      scrabbleID_D: 102,
      scrabbleID_D1955: 100,
      scrabbleID_D55_87: 119,
      scrabbleID_DNorthAmerica: 100,
      scrabbleID_F: 102,
      scrabbleID_FIN: 101,
      scrabbleID_SWE: 100,
    };
    numberTiles.forEach((version, expected) {
      test('number of tiles: $version', () {
        var letters = scrabbleSets[version]!.letters.values;
        expect(letters.fold<int>(0, (sum, letter) => sum + letter.frequency), expected);
      });
    });
  });
}
