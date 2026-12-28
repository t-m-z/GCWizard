import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/checkdigits/logic/checkdigits.dart';

void main() {
  group("isbn.checkNumber", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {
        'number': '',
        'expectedOutput': CheckDigitOutput(false, 'checkdigits_invalid_length', [''])
      },
      {
        'number': '9783446469471',
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '3446193138', // ISBN-10, first digit is not 0
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '0306406152', // ISBN-10
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '080442957X', // ISBN-10, check digit X
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '3446193137',
        'expectedOutput': CheckDigitOutput(false, '3446193138', [
          '2446193137',
          '3946193137',
          '3406193137',
          '3443193137',
          '3446393137',
          '3446173137',
          '3446196137',
          '3446193537',
          '3446193197',
        ])
      },
      {
        'number': '9783446469470',
        'expectedOutput': CheckDigitOutput(false, '9783446469471', [
          '0783446469470',
          '9483446469470',
          '9793446469470',
          '9780446469470',
          '9783546469470',
          '9783416469470',
          '9783447469470',
          '9783446169470',
          '9783446479470',
          '9783446466470',
          '9783446469570',
          '9783446469440',
        ])
      },
      {
        'number': '9783446469472',
        'expectedOutput': CheckDigitOutput(false, '9783446469471', [
          '8783446469472',
          '9083446469472',
          '9773446469472',
          '9786446469472',
          '9783346469472',
          '9783476469472',
          '9783445469472',
          '9783446769472',
          '9783446459472',
          '9783446462472',
          '9783446469372',
          '9783446469402',
        ])
      },
    ];

    for (var elem in _inputsToExpected) {
      test('number: ${elem['number']}', () {
        var _actual = checkDigitsCheckNumber(CheckDigitsMode.ISBN, elem['number'] as String);
        expect(_actual.correct, (elem['expectedOutput'] as CheckDigitOutput).correct);
        expect(_actual.correctDigit, (elem['expectedOutput'] as CheckDigitOutput).correctDigit);
        expect(_actual.correctNumbers, (elem['expectedOutput'] as CheckDigitOutput).correctNumbers);
      });
    }
  });

  group("isbn.calculateCheckDigit", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {
        'number': '',
        'expectedOutput': 'checkdigits_invalid_length'
      },
      {
        'number': '978344646947',
        'expectedOutput': '9783446469471'
      },
      {
        'number': '344619313',
        'expectedOutput': '3446193138'
      },
      {
        'number': '080442957',
        'expectedOutput': '080442957X'
      },
    ];

    for (var elem in _inputsToExpected) {
      test('number: ${elem['number']}', () {
        var _actual = checkDigitsCalculateCheckDigitAndNumber(CheckDigitsMode.ISBN, elem['number'] as String);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("isbn.calculateNumber", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'number': '', 'expectedOutput': ['checkdigits_invalid_length']},
      {'number': '978?44646947?', 'expectedOutput': [
        '9780446469470',
        '9781446469477',
        '9782446469474',
        '9783446469471',
        '9784446469478',
        '9785446469475',
        '9786446469472',
        '9787446469479',
        '9788446469476',
        '9789446469473',
      ]},
      {'number': '344619313?', 'expectedOutput': [
        '3446193138',
      ]},
      {'number': '08?442957?', 'expectedOutput': [
        '080442957X',
        '0814429572',
        '0824429575',
        '0834429578',
        '0844429570',
        '0854429573',
        '0864429576',
        '0874429579',
        '0884429571',
        '0894429574',
      ]},
      {'number': '?80442957X', 'expectedOutput': [
        '080442957X',
      ]},
    ];

    for (var elem in _inputsToExpected) {
      test('number: ${elem['number']}', () {
        var _actual = checkDigitsCalculateMissingDigitsAndNumber(CheckDigitsMode.ISBN, elem['number'] as String);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });
}
