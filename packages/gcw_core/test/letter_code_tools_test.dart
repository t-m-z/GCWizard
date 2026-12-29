// DTMF, Buchstabiertafeln, Wigwag, Chronogramm, Toki Pona: Fälle der alten
// Tests und die Berichtigungen.
import 'package:gcw_core/domain/spelling_alphabets/spelling_alphabets.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/telegraph_wigwag/logic/codes.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<String> _text(String id, Map<String, Object?> values) async {
  final output = await runOk(id, values);
  return output is SectionsOutput
      ? output.sections.first.output.copy!
      : output.copy!;
}

void main() {
  test('DTMF', () async {
    const encoded = {
      '': '',
      'a': '[697, 1633]',
      's': '',
      '27': '[697, 1336]\u2003[852, 1209]',
      '2h#': '[697, 1336]\u2003[941, 1477]',
    };
    for (final MapEntry(:key, :value) in encoded.entries) {
      expect(await _text('dtmf', {'input': key, 'mode': 'encode'}), value);
    }
    const decoded = {
      '': '',
      '(697.1633)': 'A',
      '697 1336 1209 852 fghi 770 1209 ': '274',
      '697': '',
      '69 1633': '',
      '697 1632': '',
      '697 1633 697 1336 1209': 'A2',
      '697 770 852 1209': '7',
    };
    for (final MapEntry(:key, :value) in decoded.entries) {
      expect(await _text('dtmf', {'input': key, 'mode': 'decode'}), value);
    }
    const all = '1234567890ABCD*#';
    final tones = await _text('dtmf', {'input': all, 'mode': 'encode'});
    expect(await _text('dtmf', {'input': tones, 'mode': 'decode'}), all);
  });

  group('Buchstabiertafeln', () {
    Future<String> encode(String input, String alphabet) => _text(
      'spelling_alphabets_crypt',
      {'input': input, 'alphabet': alphabet, 'mode': 'encode'},
    );
    Future<String> decode(String input, String alphabet) => _text(
      'spelling_alphabets_crypt',
      {'input': input, 'alphabet': alphabet, 'mode': 'decode'},
    );

    test('Fälle der alten Tests', () async {
      const text = 'gc wizard ist toll';
      const nato =
          'GOLF CHARLIE WHISKEY INDIA ZULU ALFA ROMEO DELTA INDIA SIERRA TANGO '
          'TANGO OSCAR LIMA LIMA';
      const greek = 'ΊΣΚΙΟΣ ΖΕΥΣ ΑΣΤΉΡ ΊΣΚΙΟΣ ΤΊΓΡΗΣ ΤΊΓΡΗΣ ΟΣΜΉ';
      const russian = 'СЕРГЕЙ АНТОН ТАМАРА ТАМАРА ОЛЬГА';
      expect(await encode(text, 'nato'), nato);
      expect(await decode(nato, 'nato'), 'GCWIZARDISTTOLL');
      expect(await encode(text, 'greece'), greek);
      expect(await decode(greek, 'greece'), 'ΙΖΑΙΤΤΟ');
      expect(
        await encode(text, 'greece_latin'),
        'ÍSKIOS ZEFS ASTÍR ÍSKIOS TÍGRIS TÍGRIS OSMÍ',
      );
      expect(await encode(text, 'russia'), russian);
      expect(await decode(russian, 'russia'), 'САТТО');
      expect(
        await encode(text, 'russia_latin'),
        'SERGEI ANTON TAMARA TAMARA OLGA',
      );
    });

    test('Berichtigt: kyrillische, griechische und lateinische Buchstaben', () {
      expect(encodeSpelling('щука', 'russia'), 'ЩУКА УЛЬЯНА КИЛОВАТТ АНТОН');
      expect(encodeSpelling('Ь', 'russia'), 'ЗНАК');
      expect(encodeSpelling('σάς', 'greece'), 'ΣΟΦΌΣ ΣΟΦΌΣ');
      expect(
        encodeSpelling('ABEI', 'itu_1927'),
        'AMSTERDAM BALTIMORE EDISON ITALIA',
      );
      expect(decodeSpelling('Edison Italia', 'itu_1927'), 'EI');
      expect(encodeSpelling('vy', 'quebec'), isEmpty);
    });

    test('Jede Tafel lässt sich entschlüsseln', () {
      expect(spellingAlphabets, hasLength(45));
      for (final MapEntry(:key, :value) in spellingAlphabets.entries) {
        for (final (letter, word) in value) {
          expect(word.trim(), isNotEmpty);
          expect(word, word.trim());
          expect(decodeSpelling(word, key), letter, reason: '$key $word');
        }
      }
    });

    test('Liste', () async {
      final output = await runOk('spelling_alphabets_list', {
        'alphabet': 'germany_2022',
      });
      final rows = (output as TableOutput).rows;
      expect(rows, hasLength(26));
      expect(rows.first, ['A', 'Aachen']);
    });
  });

  group('Wigwag', () {
    Future<String> encode(String input, String code) => _text(
      'telegraph_wigwag',
      {'input': input, 'code': code, 'mode': 'encode'},
    );
    Future<String> decode(String input, String code) => _text(
      'telegraph_wigwag',
      {'input': input, 'code': code, 'mode': 'decode'},
    );

    test('Buchstaben, Ziffern und Anweisungen', () async {
      expect(await encode('GC 7ü!', 'general_1872'), '1142 234 22311');
      expect(await decode('1142 234 22311', 'general_1872'), 'GC7');
      expect(await encode('gc', 'original'), '2211 121');
      expect(await encode('gc', 'general_1860'), '123 211');
      expect(
        await encode('Hi end of word use long pole and large flag', 'original'),
        '122 1 3 22221',
      );
      expect(
        await decode('231 2 5 11 555', 'general_1872'),
        'HI END OF WORD A END OF MESSAGE',
      );
      expect(await decode('99', 'general_1872'), '?');
      // UNDERSTOOD steckt nicht in DID YOU UNDERSTAND.
      expect(await encode('did you understand', 'general_1872'), '22311');
    });

    test('Mehrdeutige Codes stehen dabei', () async {
      final output = await runOk('telegraph_wigwag', {
        'input': '22311 1 22311',
        'code': 'general_1872',
        'mode': 'decode',
      });
      final table = (output as SectionsOutput).sections.last.output;
      expect((table as TableOutput).rows, [
        ['22311', '7', 'DID YOU UNDERSTAND'],
      ]);
    });

    test('Kein Zeichen teilt seinen Code mit einem anderen', () {
      for (final (:signs, commands: _) in wigwagCodes.values) {
        expect(signs.values.toSet(), hasLength(signs.length));
      }
    });
  });

  test('Chronogramm', () async {
    const cases = {
      '': (0, 0),
      'ALICIMAAMADMIDIAILACMIICLIIIDIMCAMMIDIIDIACADDIDADIILDMICALMLII': (
        14921,
        14921,
      ),
      'habemus Papam': (2000, 2005),
      'Christvs dvx; ergo trivmphvs': (1632, 1632),
      'Christus dux; ergo triumphus': (1612, 1632),
      'SVRGE O IEHOVA ATQVE DISPERGE INIMICOS TVOS': (1625, 1625),
    };
    for (final MapEntry(key: text, value: (strict, loose)) in cases.entries) {
      expect(await _text('chronogram', {'input': text}), '$strict');
      expect(
        await _text('chronogram', {'input': text, 'ju_to_iv': true}),
        '$loose',
      );
    }
    final output = await runOk('chronogram', {
      'input': 'Wyx j',
      'y_to_ii': true,
      'w_to_vv': true,
    });
    expect((output as SectionsOutput).sections.map((s) => s.output.copy), [
      '22',
      'WYX',
    ]);
  });

  test('Toki Pona', () async {
    Future<String> encode(String input, String coding) => _text('toki_pona', {
      'input': input,
      'coding': coding,
      'mode': 'encode',
    });
    Future<String> decode(String input) =>
        _text('toki_pona', {'input': input, 'mode': 'decode'});
    expect(await decode('akesi esun ilo oko uta'), 'a e i o u');
    expect(await decode('wan tu tu wan tu tu luka'), '1 2 2 1 2 2 5');
    expect(await decode('Mute tu wan'), '20 2 1');
    expect(await encode('0318', 'digits'), 'ala tu wan wan luka tu wan');
    expect(
      await encode('10 3 1 20 100', 'numbers'),
      'luka luka tu wan wan mute ale',
    );
    expect(await encode('ABC10 0', 'numbers'), 'ABC10 ala');
    expect(
      await encode('ABCQUICK1023AXYZ', 'letters'),
      'akesi bcquta ilo ckala 1023akesi xyz',
    );
    for (final number in ['100001', '99999999999999999999999']) {
      final error = await runErr('toki_pona', {
        'input': number,
        'coding': 'numbers',
        'mode': 'encode',
      });
      expect(error.code, 'error_toki_pona_number');
    }
  });
}
