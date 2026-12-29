import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/murray/logic/murray.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/pasley_telegraph/logic/pasley_telegraph.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/semaphore/logic/semaphore.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/steinheil/logic/steinheil.dart';
import 'package:gc_wizard/utils/constants.dart';

// Expected signs: images of the symbol tables with the same names.
List<String> _codes(List<List<String>> displays) => displays.map((display) => display.join()).toList();

void main() {
  group('Murray', () {
    for (final (codebook, text, codes) in [
      (MurrayCodebook.ROYALNAVY, 'PRWXYZ0', ['2346', '2456', '15', '1345', '13', '1356', '1234']),
      (MurrayCodebook.ROUCOUX, '23', ['3456', '2345']),
      (MurrayCodebook.GEOCACHINGTOOLBOX_2, 'I', ['1356']),
    ]) {
      test('$codebook: $text', () {
        expect(_codes(encodeMurray(text, codebook).displays), codes);
        expect(decodeMurray(codes, codebook).chars.join(), text);
      });
    }
  });

  group('Pasley', () {
    test('N and Z', () {
      expect(_codes(encodePasley('NZ').displays), ['67', '56']);
      expect(decodeVisualPasley(['67', '56']).text, 'NZ');
    });

    test('unknown characters are skipped', () {
      expect(_codes(encodePasley('A.B').displays), ['7', '1']);
    });

    test('sign without digit', () {
      expect(decodeVisualPasley(['26', '37']).text, UNKNOWN_ELEMENT);
    });
  });

  group('Semaphore', () {
    test('letters need no leading sign', () {
      expect(_codes(encodeSemaphore('A').displays), ['l4r5']);
    });

    test('space, digits and back', () {
      const text = 'AB 12 C';
      final codes = _codes(encodeSemaphore(text).displays);
      expect(decodeSemaphore(codes).chars.join(), text);
    });

    test('sign without digit', () {
      expect(decodeSemaphore(['l1r2', 'r3r4']).chars.join(), UNKNOWN_ELEMENT);
    });
  });

  group('Steinheil', () {
    test('7 differs from S', () {
      expect(_codes(encodeSteinheil('7S').displays), ['cefh', 'cdef']);
      expect(decodeSteinheil(['cefh', 'cdef']).chars.join(), '7S');
    });

    test('SCH and CH after encoding', () {
      encodeSteinheil('SCHACH');
      expect(decodeSteinheil(['bdeg', 'efgh']).chars, ['SCH', 'CH']);
    });
  });
}
