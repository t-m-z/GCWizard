// Tastaturen. Mit der alten App verglichen; was hier anders ist, folgt den
// Tabellen von X.Org (xkeyboard-config).
import 'package:gcw_core/domain/keyboards/layouts.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/keyboard_numbers/logic/number_rows.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _letters =
    'abcdefghijklmnopqrstuvwxyzäöüABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ1234567890';

void main() {
  group('Belegungen', () {
    // Aus den Tests der alten App; nur Dvorak ist dort um eine Taste verschoben
    // (Typ I nur in der untersten Reihe) und AZERTY enthielt Zeichen der N'Ko-Schrift statt der Anführungszeichen.
    const expected = {
      'qwertz_t1': _letters,
      'qwerty_us_int': 'abcdefghijklmnopqrstuvwxzy\';[ABCDEFGHIJKLMNOPQRSTUVWXZY":{1234567890',
      'dvorak': 'axje.uidchtnmbrl\'poygk,q;f-s/AXJE>UIDCHTNMBRL"POYGK<Q:F_S?1234567890',
      'dvorak_ii': 'axje.iuhcdrnmbtzüpoygk,qöfls?AXJE:IUHCDRNMBTZÜPOYGK;QÖFLSß1234567890',
      'dvorak_i1': 'axje.uidchtnmbrläpoygk,üöfßsqAXJE:UIDCHTNMBRLÄPOYGK;ÜÖF?SQ1234567890',
      'ristome': 'zkgarniudehsüäwjqolctmpvxbyföZKGARNIUDEHSÜÄWJQOLCTMPVXBYFÖ1234567890',
      'colemak': 'abcsftdhuneimky;qprglvwxzj\'o[ABCSFTDHUNEIMKY:QPRGLVWXZJ"O{1234567890',
      'neo': 'uzäaleosgnrtmbfqxciwhpvöükydßUZÄALEOSGNRTMBFQXCIWHPVÖÜKYDẞ1234567890',
      'bone': 'cöüiueoblnrszymwjatxhädvfpqgßCÖÜIUEOBLNRSZYMWJATXHÄDVFPQGẞ1234567890',
      'fra_bepo': 'akxipe,cdtsrq\'ljbouèv.éyà^mnzAKXIPE;CDTSRQ?LJBOUÈV:ÉYÀ!MNZ"«»()@+-/*',
      'fra_azerty': 'qbcdefghijkl.noparstuvzxwy/m-QBCDEFGHIJKL?NOPARSTUVZXWY\\M–àéèê()‘’«»',
    };
    for (final MapEntry(key: layout, value: text) in expected.entries) {
      test(layout, () {
        expect(convertKeyboard(_letters, 'qwertz_t1', layout), (
          text: text,
          missing: '',
        ));
      });
    }

    test('hin und zurück auf jeder Tastatur', () {
      for (final from in keyboardLayouts.keys) {
        for (final to in keyboardLayouts.keys) {
          final (:text, missing: _) = convertKeyboard('ax5 K', from, to);
          expect(
            convertKeyboard(text, to, from).text,
            'ax5 K',
            reason: '$from $to',
          );
        }
      }
    });

    test('jede Taste hat höchstens ein Zeichen je Ebene', () {
      for (final MapEntry(key: name, value: layout)
          in keyboardLayouts.entries) {
        expect(layout.plain, hasLength(4), reason: name);
        // 47 Tasten schreiben überall mindestens Buchstaben und Ziffern.
        expect(layout.keys.length, greaterThanOrEqualTo(92), reason: name);
      }
    });

    test('US-Zeichen neben der Eingabetaste', () {
      expect(convertKeyboard(r'\|', 'qwerty_us_int', 'qwertz_t1').text, "#'");
      expect(convertKeyboard('[]{}', 'dvorak', 'qwerty_us_int').text, '-=_+');
      expect(convertKeyboard("#'", 'qwertz_t1', 'dvorak_i2').text, '-_');
    });

    test('Zeichen auf zwei Tasten', () {
      expect(convertKeyboard('/', 'dvorak_ii', 'qwertz_t1').text, '+');
      expect(convertKeyboard('/', 'dvorak_ii', 'qwerty_us_int').text, ']');
    });

    test('Zeichen ohne Gegenstück werden genannt', () async {
      final output = await runOk('keyboard_layout', {
        'input': 'a€b\n漢',
        'from': 'qwertz_t1',
        'to': 'dvorak',
      }) as SectionsOutput;
      expect((output.sections[0].output as TextOutput).value, 'ax\n');
      expect((output.sections[1].output as TextOutput).value, '€ 漢');
      expect(
        await runOk('keyboard_layout', {'input': 'zy'}),
        isA<TextOutput>().having((o) => o.value, 'Text', 'yz'),
      );
    });
  });

  group('Ziffern', () {
    test('jede Reihe hin und zurück', () {
      for (final row in numberRows) {
        final symbols = digitsToSymbols('1234567890 .', row);
        expect(symbols, '${row.symbols} .', reason: row.nameKey);
        expect(
          symbolsToDigits(symbols, row),
          '1234567890 .',
          reason: row.nameKey,
        );
      }
    });

    test('Tool', () async {
      final encoded = await runOk('keyboard_numbers', {
        'input': '2024',
        'mode': 'encode',
      });
      expect((encoded as TableOutput).rows, hasLength(19));
      expect(encoded.rows.first, [
        'keyboard_numbers.name_qwertz_ristome_dvorak',
        r'"="$',
      ]);
      final decoded = await runOk('keyboard_numbers', {
        'input': '€x',
        'mode': 'decode',
      });
      expect((decoded as TableOutput).rows[1], [
        'keyboard_numbers.name_neo',
        '7□',
      ]);
    });

    test('frühere Zeichen von Neo 5 bleiben lesbar', () {
      final row = numberRows.singleWhere((r) => r.nameKey.endsWith('neo_5'));
      expect(symbolsToDigits('¹²³𝛘\u2329\u232a𝛐', row), '1237890');
    });
  });
}
