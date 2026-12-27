import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/fleissner/logic/fleissner.dart';

void main() {
  const grille2 = 'OX\nXX';
  const grille4 = 'OXXX\nXOXO\nXXXX\nXOXX';
  const grille6 = 'XXOXXO\nXXXXXX\nOOOXOX\nXXXXXX\nXOXXXX\nXOXXOX';

  group("Fleissner.validateFleissnerGrille:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'grille': '', 'expectedOutput': FleissnerErrorCode.GRILLE_EMPTY},
      {'grille': '\n\n', 'expectedOutput': FleissnerErrorCode.GRILLE_EMPTY},
      {'grille': 'OXX\nXX', 'expectedOutput': FleissnerErrorCode.GRILLE_NOT_SQUARE},
      {'grille': 'OXXX\nXXXX', 'expectedOutput': FleissnerErrorCode.GRILLE_NOT_SQUARE},
      {'grille': 'OOX\nXXX\nXXX', 'expectedOutput': FleissnerErrorCode.GRILLE_ODD_SIZE},
      {'grille': 'OO\nXX', 'expectedOutput': FleissnerErrorCode.GRILLE_OVERLAPPING_HOLES},
      {'grille': 'OXXX\nXXXO\nXOXX\nXXOX', 'expectedOutput': FleissnerErrorCode.GRILLE_OVERLAPPING_HOLES},
      {'grille': 'XX\nXX', 'expectedOutput': FleissnerErrorCode.GRILLE_MISSING_HOLES},
      {'grille': 'OXXX\nXOXO\nXXXX\nXXXX', 'expectedOutput': FleissnerErrorCode.GRILLE_MISSING_HOLES},
      {'grille': grille2, 'expectedOutput': FleissnerErrorCode.OK},
      {'grille': grille4, 'expectedOutput': FleissnerErrorCode.OK},
      {'grille': grille6, 'expectedOutput': FleissnerErrorCode.OK},
      {'grille': 'o...\r\n.0.O\r\n....\r\n.o..\r\n', 'expectedOutput': FleissnerErrorCode.OK},
      {'grille': 'O   \n O O\n    \n O  ', 'expectedOutput': FleissnerErrorCode.OK},
    ];

    for (var elem in _inputsToExpected) {
      test('grille: ${elem['grille']}', () {
        expect(validateFleissnerGrille(elem['grille'] as String), elem['expectedOutput']);
      });
    }
  });

  group("Fleissner.encryptFleissner:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input': '', 'grille': grille4, 'errorCode': FleissnerErrorCode.OK, 'expectedOutput': ''},
      {'input': 'GCWI', 'grille': '', 'errorCode': FleissnerErrorCode.GRILLE_EMPTY, 'expectedOutput': ''},
      {'input': 'GCWI', 'grille': 'OO\nXX', 'errorCode': FleissnerErrorCode.GRILLE_OVERLAPPING_HOLES, 'expectedOutput': ''},

      // clockwise
      {'input': 'GCWI', 'grille': grille2, 'errorCode': FleissnerErrorCode.OK, 'expectedOutput': 'GCIW'},
      {'input': 'GCWIGCWI', 'grille': grille2, 'errorCode': FleissnerErrorCode.OK, 'expectedOutput': 'GCIWGCIW'},
      {'input': 'Geocaching Wizard', 'grille': grille4, 'errorCode': FleissnerErrorCode.OK, 'expectedOutput': 'GZNACEHOGAWRDCII'},
      {
        'input': 'Wikipedia die freie Online Enzyklopaedie',
        'grille': grille6,
        'errorCode': FleissnerErrorCode.OK,
        'expectedOutput': 'KNWDLIIELFIOKIPREEPNAEENIDEEDIZIEYAO'
      },
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, grille: ${elem['grille']}', () {
        var _actual = encryptFleissner(elem['input'] as String, elem['grille'] as String);
        expect(_actual.output, elem['expectedOutput']);
        expect(_actual.errorCode, elem['errorCode']);
      });
    }

    test('fills incomplete squares with letters', () {
      var _actual = encryptFleissner('GCWIZ', grille2);
      expect(_actual.output, matches(RegExp(r'^GCIWZ[A-Z]{3}$')));
    });

    test('used grille and grid', () {
      var _actual = encryptFleissner('GCWIGCWI', '0.\n..');
      expect(_actual.grille, 'OX\nXX');
      expect(_actual.grid, 'G C\nI W\n\nG C\nI W');
    });
  });

  group("Fleissner.decryptFleissner:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input': '', 'grille': grille4, 'errorCode': FleissnerErrorCode.OK, 'expectedOutput': ''},
      {'input': 'GCIW', 'grille': '', 'errorCode': FleissnerErrorCode.GRILLE_EMPTY, 'expectedOutput': ''},
      {'input': 'GCIWG', 'grille': grille2, 'errorCode': FleissnerErrorCode.CIPHERTEXT_LENGTH, 'expectedOutput': ''},

      {'input': 'GCIWGCIW', 'grille': grille2, 'errorCode': FleissnerErrorCode.OK, 'expectedOutput': 'GCWIGCWI'},
      {'input': 'gzna cehO\ngawr dcii', 'grille': grille4, 'errorCode': FleissnerErrorCode.OK, 'expectedOutput': 'GEOCACHINGWIZARD'},
      {
        'input': 'KNWDLIIELFIOKIPREEPNAEENIDEEDIZIEYAO',
        'grille': grille6,
        'errorCode': FleissnerErrorCode.OK,
        'expectedOutput': 'WIKIPEDIADIEFREIEONLINEENZYKLOPAEDIE'
      },
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, grille: ${elem['grille']}', () {
        var _actual = decryptFleissner(elem['input'] as String, elem['grille'] as String);
        expect(_actual.output, elem['expectedOutput']);
        expect(_actual.errorCode, elem['errorCode']);
      });
    }
  });

  group("Fleissner.counterclockwise:", () {
    List<Map<String, String>> _inputsToExpected = [
      {'plain': 'GCWI', 'grille': grille2, 'cipher': 'GICW'},
      {'plain': 'GEOCACHINGWIZARD', 'grille': grille4, 'cipher': 'GANZAEROGCWHICDI'},
      {'plain': 'WIKIPEDIADIEFREIEONLINEENZYKLOPAEDIE', 'grille': grille6, 'cipher': 'DNWKLILOIPIEKIPAEEFNREENDDEIIEZIOYAE'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['plain']}, grille: ${elem['grille']}', () {
        expect(encryptFleissner(elem['plain']!, elem['grille']!, clockwise: false).output, elem['cipher']);
        expect(decryptFleissner(elem['cipher']!, elem['grille']!, clockwise: false).output, elem['plain']);
      });
    }
  });

  group("Fleissner.ignoreSpaces:", () {
    List<Map<String, String>> _inputsToExpected = [
      {'plain': 'A  B', 'grille': grille2, 'cipher': 'A B '},
      {'plain': 'GEOCACHING IS IT', 'grille': grille4, 'cipher': 'GSNACEHOG  ITCII'},
    ];

    for (var elem in _inputsToExpected) {
      test('keep spaces, input: ${elem['plain']}, grille: ${elem['grille']}', () {
        expect(encryptFleissner(elem['plain']!, elem['grille']!, ignoreSpaces: false).output, elem['cipher']);
        expect(decryptFleissner(elem['cipher']!, elem['grille']!, ignoreSpaces: false).output, elem['plain']);
      });
    }

    test('line breaks and tabs are always removed', () {
      expect(encryptFleissner('G\r\nC\tW\nI', grille2, ignoreSpaces: false).output, 'GCIW');
      expect(decryptFleissner('GC\nIW', grille2, ignoreSpaces: false).output, 'GCWI');
    });

    test('leading and trailing spaces are ignored', () {
      expect(encryptFleissner('  A  B \n ', grille2, ignoreSpaces: false).output, 'A B ');
      expect(encryptFleissner('   ', grille2, ignoreSpaces: false).output, '');
      expect(decryptFleissner(' GCIW  ', grille2, ignoreSpaces: false).output, 'GCWI');
      expect(decryptFleissner(' GCIW   ', grille2, ignoreSpaces: false).output, 'GCWI');
      expect(decryptFleissner('    ', grille2, ignoreSpaces: false).output, '');
      expect(fleissnerGrilleSizeForText(' GEOCACHINGWIZARD ', ignoreSpaces: false), 4);
    });

    test('outer spaces which are part of the cipher text are kept', () {
      expect(decryptFleissner('A B ', grille2, ignoreSpaces: false).output, 'A  B');
    });

    test('spaces count for the length of the cipher text', () {
      expect(decryptFleissner('GC IW', grille2, ignoreSpaces: true).errorCode, FleissnerErrorCode.OK);
      expect(decryptFleissner('GC IW', grille2, ignoreSpaces: false).errorCode, FleissnerErrorCode.CIPHERTEXT_LENGTH);
    });

    test('spaces count for the size of the random grille', () {
      expect(fleissnerGrilleSizeForText('GEOCACHING WIZARD', ignoreSpaces: true), 4);
      expect(fleissnerGrilleSizeForText('GEOCACHING WIZARD', ignoreSpaces: false), 6);
    });
  });

  group("Fleissner.createRandomFleissnerGrille:", () {
    for (var size in [2, 4, 6, 8, 20]) {
      test('size: $size', () {
        var random = Random(size);
        for (var i = 0; i < 50; i++) {
          var grille = createRandomFleissnerGrille(size, random: random);
          expect(validateFleissnerGrille(grille), FleissnerErrorCode.OK);

          var input = 'GEOCACHING';
          var encrypted = encryptFleissner(input, grille, random: random).output;
          expect(decryptFleissner(encrypted, grille).output, startsWith(input));
        }
      });
    }

    test('invalid sizes', () {
      expect(() => createRandomFleissnerGrille(0), throwsArgumentError);
      expect(() => createRandomFleissnerGrille(5), throwsArgumentError);
    });
  });

  group("Fleissner.fleissnerGrilleSizeForText:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'length': 0, 'expectedOutput': 4},
      {'length': 16, 'expectedOutput': 4},
      {'length': 17, 'expectedOutput': 6},
      {'length': 36, 'expectedOutput': 6},
      {'length': 37, 'expectedOutput': 8},
      {'length': 1000, 'expectedOutput': 20},
    ];

    for (var elem in _inputsToExpected) {
      test('length: ${elem['length']}', () {
        expect(fleissnerGrilleSizeForText('A' * (elem['length'] as int)), elem['expectedOutput']);
      });
    }
  });
}
