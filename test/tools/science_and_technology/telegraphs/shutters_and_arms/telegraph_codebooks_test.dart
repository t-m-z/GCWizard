import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/chappe/logic/chappe.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/edelcrantz/logic/edelcrantz_telegraph.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/foy_breguet/logic/foy_breguet.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/ohlsen_telegraph/logic/ohlsen_telegraph.dart'
    as ohlsen;
import 'package:gc_wizard/tools/science_and_technology/telegraphs/prussia_telegraph/logic/prussian_telegraph.dart';
import 'package:gc_wizard/utils/constants.dart';

List<String> _codes(List<List<String>> displays) => displays.map((display) => display.join()).toList();

void main() {
  // Expected signs: images of the symbol table foybreguet.
  group('Foy-Breguet', () {
    const text = 'CDEKLPQRTUV';
    const codes = [
      ...['101b50', '101a505a', '101a50', '10505a', '101b505b', '101u505o'],
      ...['101l505o', '101b505o', '101a505o', '101r505o', '101o505o'],
    ];

    test('own tool', () {
      expect(_codes(encodeFoyBreguet(text).displays), codes);
      expect(decodeVisualFoyBreguet(codes).text, text.split('').join(' '));
    });

    test('Chappe', () {
      expect(_codes(encodeChappe(text, ChappeCodebook.FOYBREGUET).displays), codes);
    });

    test('only A/W and S/Z share a sign', () {
      final all = _codes(encodeFoyBreguet('ABCDEFGHIJKLMNOPQRSTUVWXYZ').displays);
      expect(all.toSet().length, 24);
    });
  });

  group('Edelcrantz', () {
    for (final codebook in [EdelcrantzCodebook.YEAR_1808, EdelcrantzCodebook.MUSEUM]) {
      test('$codebook: digits', () {
        expect(decodeTextEdelcrantzTelegraph('001 002 003 004 005 006 007', codebook, true).text, '1234567');
        expect(decodeTextEdelcrantzTelegraph('765 774', codebook, true).text, 'äö');
      });

      test('$codebook: night', () {
        for (final digit in '1234567'.split('')) {
          final code = encodeEdelcrantzTelegraph(digit, codebook, false).displays.single.join();
          final text = decodeTextEdelcrantzTelegraph(code, codebook, false);
          expect(text.text, digit);
          expect(decodeVisualEdelcrantzTelegraph([text.displays.single.join()], codebook, false).text, digit);
        }
      });
    }

    test('night without meaning', () {
      expect(decodeVisualEdelcrantzTelegraph(['a1'], EdelcrantzCodebook.MUSEUM, false).text, UNKNOWN_ELEMENT);
      expect(decodeTextEdelcrantzTelegraph('x 9', EdelcrantzCodebook.MUSEUM, false).text, UNKNOWN_ELEMENT * 2);
    });
  });

  test('Ohlsen: the shutters add up to the code', () {
    for (var i = 0; i < 100; i++) {
      final code = i.toString().padLeft(3, '0');
      expect(ohlsen.segmentToCode(ohlsen.decodeTextOhlsenTelegraph(code).displays.single), code);
    }
  });

  group('Prussia', () {
    for (final (code, segments, text) in [
      ('4.14.10', 'a1a4b1b4', 'DER TELEGRAPHIST KANN DEN TELEGRAPHEN VERLASSEN.'),
      ('4.24.20', 'a2a4b2b4', 'FORTSETZUNG DER ABGEBROCHENEN DEPESCHE.'),
      ('4.100', 'a1a4', 'ERWARTET EINE DEPESCHE.'),
      ('04.20', 'b2b4', 'DIE DEPESCHE WIRD ABGEBROCHEN.'),
      ('124.3', 'a1b2c3c4', 'CITISSIME VON STATION 12'),
      ('125.1', 'a1b2c1c5', 'AN STATION 12'),
    ]) {
      test(code, () {
        expect(decodeTextPrussianTelegraph(code).text, text);
        expect(decodeVisualPrussianTelegraph([segments]).text, text);
      });
    }

    test('unknown', () {
      expect(decodeTextPrussianTelegraph('12345').text, UNKNOWN_ELEMENT);
    });
  });
}
