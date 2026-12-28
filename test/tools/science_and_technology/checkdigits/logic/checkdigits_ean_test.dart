import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/checkdigits/logic/checkdigits.dart';

void main() {
  group("ean.checkNumber", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {
        'number': '',
        'expectedOutput': CheckDigitOutput(false, 'checkdigits_invalid_length', [''])
      },
      {
        'number': '1234567890128',
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '1234567890127',
        'expectedOutput': CheckDigitOutput(false, '1234567890128', [
          '2234567890127',
          '1934567890127',
          '1244567890127',
          '1231567890127',
          '1234667890127',
          '1234537890127',
          '1234568890127',
          '1234567590127',
          '1234567800127',
          '1234567897127',
          '1234567890227',
          '1234567890197',
        ])
      },
      {
        'number': '96385074', // EAN-8
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '12345670', // EAN-8, check digit 0
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '4006381333931', // EAN-13
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '5901234123457', // EAN-13
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '4012345000092', // EAN-13
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '4006381333900', // EAN-13, check digit 0
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '12345678901231', // GTIN-14
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '123456789012345675', // SSCC
        'expectedOutput': CheckDigitOutput(true, '', [''])
      },
      {
        'number': '12345677',
        'expectedOutput': CheckDigitOutput(false, '12345670', [
          '22345677',
          '15345677',
          '12445677',
          '12375677',
          '12346677',
          '12345977',
          '12345687',
        ])
      },
    ];

    for (var elem in _inputsToExpected) {
      test('number: ${elem['number']}', () {
        var _actual = checkDigitsCheckNumber(CheckDigitsMode.EAN_GTIN, elem['number'] as String);
        expect(_actual.correct, (elem['expectedOutput'] as CheckDigitOutput).correct);
        expect(_actual.correctDigit, (elem['expectedOutput'] as CheckDigitOutput).correctDigit);
        expect(_actual.correctNumbers, (elem['expectedOutput'] as CheckDigitOutput).correctNumbers);
      });
    }
  });

  group("ean.calculateCheckDigit", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {
        'number': '',
        'expectedOutput': 'checkdigits_invalid_length'
      },
      {
        'number': '123456789012',
        'expectedOutput': '1234567890128'
      },
      {
        'number': '1234567',
        'expectedOutput': '12345670'
      },
      {
        'number': '9638507',
        'expectedOutput': '96385074'
      },
      {
        'number': '1234567890123',
        'expectedOutput': '12345678901231'
      },
      {
        'number': '12345678901234567',
        'expectedOutput': '123456789012345675'
      },
    ];

    for (var elem in _inputsToExpected) {
      test('number: ${elem['number']}', () {
        var _actual = checkDigitsCalculateCheckDigitAndNumber(CheckDigitsMode.EAN_GTIN, elem['number'] as String);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("ean.calculateNumber", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'number': '', 'expectedOutput': ['checkdigits_invalid_length']},
      {'number': '1234567?', 'expectedOutput': [
        '12345670',
      ]},
      {'number': '?234567?', 'expectedOutput': [
        '02345673',
        '12345670',
        '22345677',
        '32345674',
        '42345671',
        '52345678',
        '62345675',
        '72345672',
        '82345679',
        '92345676',
      ]},
    ];

    for (var elem in _inputsToExpected) {
      test('number: ${elem['number']}', () {
        var _actual = checkDigitsCalculateMissingDigitsAndNumber(CheckDigitsMode.EAN_GTIN, elem['number'] as String);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });
}
