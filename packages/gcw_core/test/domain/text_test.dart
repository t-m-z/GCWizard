import 'package:gcw_core/domain/text/text.dart';
import 'package:test/test.dart';

void main() {
  group("insertEveryNthCharacter:", () {
    List<Map<String, Object?>> inputsToExpected = [
      {
        'input': 'ABCDEFGHIJ',
        'n': 3,
        'textToInsert': '',
        'expectedOutput': 'ABCDEFGHIJ',
      },
      {
        'input': 'ABCDEFGHIJ',
        'n': 3,
        'textToInsert': '1',
        'expectedOutput': 'ABC1DEF1GHI1J',
      },
      {
        'input': 'ABCDEFGHIJ',
        'n': 3,
        'textToInsert': '123',
        'expectedOutput': 'ABC123DEF123GHI123J',
      },
      {
        'input': 'ABCDEFGHI',
        'n': 3,
        'textToInsert': '123',
        'expectedOutput': 'ABC123DEF123GHI',
      },
    ];

    for (var elem in inputsToExpected) {
      test(
        'input: ${elem['input']}, n: ${elem['n']}, textToInsert: ${elem['textToInsert']}',
        () {
          var actual = insertEveryNthCharacter(
            elem['input'] as String,
            elem['n'] as int,
            elem['textToInsert'] as String,
          );
          expect(actual, elem['expectedOutput']);
        },
      );
    }
  });

  group("isUpperCase:", () {
    List<Map<String, Object?>> inputsToExpected = [
      {'letter': '', 'expectedOutput': false},

      {'letter': 'A', 'expectedOutput': true},
      {'letter': 'AA', 'expectedOutput': true},

      {'letter': 'AAa', 'expectedOutput': false},
      {'letter': 'a', 'expectedOutput': false},
      {'letter': 'aA', 'expectedOutput': false},

      {'letter': 'ß', 'expectedOutput': false},
    ];

    for (var elem in inputsToExpected) {
      test('letter: ${elem['letter']}', () {
        var actual = isUpperCase(elem['letter'] as String);
        expect(actual, elem['expectedOutput']);
      });
    }
  });

  group("toUpperCaseWithSZ:", () {
    List<Map<String, Object?>> inputsToExpected = [
      {'input': '', 'expectedOutput': ''},
      {'input': '123', 'expectedOutput': '123'},
      {'input': 'A', 'expectedOutput': 'A'},
      {'input': 'Aaa', 'expectedOutput': 'AAA'},
      {'input': 'ß', 'expectedOutput': 'ẞ'},
      {'input': 'ßẞ', 'expectedOutput': 'ẞẞ'},
      {'input': 'außer', 'expectedOutput': 'AUẞER'},
      {'input': 'xyzäöüß', 'expectedOutput': 'XYZÄÖÜẞ'},
      {'input': 'XYZÄÖÜẞABC', 'expectedOutput': 'XYZÄÖÜẞABC'},
      {'input': 'XYZÄÖÜ123ßABC', 'expectedOutput': 'XYZÄÖÜ123ẞABC'},
    ];

    for (var elem in inputsToExpected) {
      test('input: ${elem['input']}', () {
        var actual = toUpperCaseWithSZ(elem['input'] as String);
        expect(actual, elem['expectedOutput']);
      });
    }
  });

  test('removeAccents', () {
    expect(removeAccents('Crème brûlée, Ñandú'), 'Creme brulee, Nandu');
    expect(removeAccents('Äß ÇŁ'), 'AEss CL');
  });

  test('normalizeUmlauts', () {
    expect(normalizeUmlauts('äöüßæ ÄÖÜẞÆ é1'), 'aeoeuessae AEOEUESSAE é1');
    expect(normalizeUmlauts(''), '');
  });
}
