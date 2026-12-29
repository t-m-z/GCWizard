// Codetabellen der optischen Telegrafen und die Eingabe durch Antippen.
import 'package:gcw_core/domain/optical_telegraphs/codes.dart';
import 'package:gcw_core/domain/optical_telegraphs/display_code.dart';
import 'package:gcw_core/domain/optical_telegraphs/murray_codes.dart';
import 'package:gcw_core/domain/optical_telegraphs/scenes.dart';
import 'package:gcw_core/domain/optical_telegraphs/shifted_codes.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

/// Zeichen von [signs], die sich ein Bild teilen, je Bild als ein Text.
Set<String> _shared(DisplayCode code, String signs) => {
  for (final sign in signs.split(''))
    if (code.segmentsOf(sign) case final segments?)
      if (code.textsOf(segments) case final texts when texts.length > 1)
        texts.join(),
};

const _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _all = '$_letters${'ÄÖÜ0123456789'}';

void main() {
  group('Codetabellen', () {
    // Was sich nicht eindeutig lesen lässt, ist gewollt; alles andere wäre ein
    // Tippfehler in der Tabelle.
    test('teilen sich nur bekannte Zeichen ein Bild', () {
      expect(_shared(pasleyCode, _all), isEmpty);
      expect(_shared(pophamCode, _all), isEmpty);
      expect(_shared(semaphoreCode, _all), isEmpty);
      expect(_shared(steinheilCode, _all), {'CK', 'G9', 'IJ', 'O0', 'UV'});
      expect(_shared(murrayRoyalNavy, _all), isEmpty);
      expect(_shared(murrayFischer2003, _all), {'C!'});
      expect(_shared(murrayFischer2007, _all), {'C!', 'WÄ'});
      expect(_shared(murrayRoucoux, _all), {'IJ', 'UV'});
      expect(_shared(murrayToolbox2, _all), isEmpty);
      expect(_shared(murrayToolbox3, _all), isEmpty);
    });

    test('Reihenfolge der Segmente spielt keine Rolle', () {
      expect(murrayRoyalNavy.textsOf(['6', '4', '3', '2']), ['P']);
      expect(murrayRoyalNavy.textsOf(['2', '4', '5', '6']), ['R']);
    });

    test('Zeichen aus mehreren Buchstaben', () {
      expect(steinheilCode.encode('Sch', words: true), hasLength(1));
      expect(steinheilCode.encode('Sch'), hasLength(3));
    });

    test(
      'Steinheil: jedes Zeichen beginnt links, auch nach dem Verschieben',
      () {
        for (final sign in ['A', 'D', 'E', 'N', 'R', 'T']) {
          final shifted = [
            for (final point in steinheilCode.segmentsOf(sign)!)
              String.fromCharCode(point.codeUnitAt(0) + 1),
          ];
          expect(steinheilCode.textsOf(shifted), contains(sign));
        }
      },
    );
  });

  group('Umschaltzeichen', () {
    test('Pasley hin und zurück', () {
      const text = 'GEHE 12 NORD 90';
      final displays = encodePasley(text);
      expect(decodePasley([for (final d in displays) d.toSet()]), text);
    });

    test('Winkeralphabet hin und zurück', () {
      const text = 'JA 10 JB 9';
      final displays = encodeSemaphore(text);
      expect(decodeSemaphore([for (final d in displays) d.toSet()]), text);
    });

    test('Winkeralphabet: Steuerzeichen und Zeichen ohne Ziffer', () {
      expect(
        decodeSemaphore([semaphoreCancel.toSet(), semaphoreError.toSet()]),
        ' [CANCEL]  [ERROR] ',
      );
      expect(
        decodeSemaphore([
          semaphoreDigitsFollow.toSet(),
          semaphoreCode.segmentsOf('Z')!.toSet(),
        ]),
        unknownDisplay,
      );
    });
  });

  group('Eingabe durch Antippen', () {
    test('ein Tippen schaltet um', () {
      expect(murrayInput.tapped('', '3'), '3');
      expect(murrayInput.tapped('3', '1'), '13');
      expect(murrayInput.tapped('13', '3'), '1');
      expect(murrayInput.tapped('12 1', '1'), '12 ');
    });

    test('Unlesbares bleibt stehen', () {
      expect(murrayInput.tapped('12 x', '1'), '12 x 1');
      expect(murrayInput.read('12 x').unreadable, 'x');
    });

    test('nächstes Zeichen, löschen', () {
      expect(DisplayInput.next(''), '- ');
      expect(DisplayInput.next('12'), '12 ');
      expect(DisplayInput.next('12 '), '12 - ');
      expect(DisplayInput.removeLast('12 34'), '12 ');
      expect(DisplayInput.removeLast('12 '), '');
    });

    test('was geschrieben wird, lässt sich lesen', () {
      for (final input in [
        murrayInput,
        pasleyInput,
        pophamInput,
        steinheilInput,
        semaphoreInput,
      ]) {
        final displays = [
          input.segments.toSet(),
          <String>{},
          {input.segments.last},
        ];
        expect(input.read(input.write(displays)).displays, displays);
      }
    });

    test('jedes Segment ist antippbar', () {
      for (final input in [
        murrayInput,
        pasleyInput,
        pophamInput,
        steinheilInput,
        semaphoreInput,
      ]) {
        final ids = {for (final s in input.scene(const {}).shapes) ?s.id};
        expect(ids, input.segments.toSet());
      }
    });

    test('jedes Winkerzeichen lässt sich antippen', () {
      for (final sign in _letters.split('')) {
        final code = semaphoreCode.segmentsOf(sign)!;
        var text = '';
        for (final flag in code) {
          text = semaphoreInput.tapped(text, flag);
        }
        expect(semaphoreInput.read(text).displays.single, code.toSet());
      }
    });

    test('Winker: oben und unten steht ein Arm allein auf seiner Seite', () {
      expect(semaphoreInput.tapped('l2l3', 'l1'), 'l1');
      expect(semaphoreInput.tapped('l1', 'l3'), 'l3');
      expect(semaphoreInput.tapped('l2l4', 'l3'), 'l2l3');
    });
  });
}
