import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/_common/logic/teletypewriter.dart';

void main() {
  group("Teletypewriter.encode codes according to the standards:", () {
    List<(TeletypewriterCodebook, String, String)> _inputsToExpected = [
      (TeletypewriterCodebook.CCITT_ITA1_EU, 'YJ36', '4 9 8 4 9'),
      // carriage return, line feed
      (TeletypewriterCodebook.CCITT_ITA2_1931, '\r\n', '8 2'),
      (TeletypewriterCodebook.CCITT_ITA2_MTK2, '\r\n', '8 2'),
      (TeletypewriterCodebook.CCITT_ITA2_USTTY, '\r\n', '8 2'),
      (TeletypewriterCodebook.CCITT_ITA3, '\r\n', '97 13'),
      (TeletypewriterCodebook.CCITT_ITA4, '\r\n', '16 4'),
      (TeletypewriterCodebook.CCIR476, '\r\n', '120 108'),
      (TeletypewriterCodebook.ALGOL, '\r\n', '8 2'),
      (TeletypewriterCodebook.CCITT_ITA2_USTTY, r'$!#&', '27 9 13 20 26'),
      (TeletypewriterCodebook.CCITT_ITA4, 'A-', '6 54 6'),
      (TeletypewriterCodebook.TTS, 'AB12ab', '6 50 62 39 6 50'),
      (TeletypewriterCodebook.TTS, '2A', '62 39 54 6'),
      (TeletypewriterCodebook.ZC1, 'A€B', '192 193'),
    ];

    for (var (codebook, input, expected) in _inputsToExpected) {
      test('$codebook input: ${input.trim()}', () {
        expect(encodeTeletypewriter(input, codebook), expected);
      });
    }
  });

  group("Teletypewriter.decode codes according to the standards:", () {
    List<(TeletypewriterCodebook, List<int>, String)> _inputsToExpected = [
      (TeletypewriterCodebook.CCITT_ITA2_MTK2, [3, 25, 27, 23], 'AB1'),
      (TeletypewriterCodebook.CCITT_ITA2_MTK2, [0, 12, 1, 31, 12], 'НЕN'),
      (TeletypewriterCodebook.CCITT_ITA2_USTTY, [27, 5, 9], r'🔔$'),
      (TeletypewriterCodebook.TTS, [6, 62, 6, 39, 54, 50], 'Aa2B'),
    ];

    for (var (codebook, input, expected) in _inputsToExpected) {
      test('$codebook input: $input', () {
        expect(decodeTeletypewriter(input, codebook), expected);
      });
    }
  });
}
