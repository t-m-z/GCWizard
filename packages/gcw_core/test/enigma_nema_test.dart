// Enigma, NEMA, Buchchiffre, Ersetzen, ASCII, UPC, Zeichen zählen und
// Buchstabenhäufigkeit.
import 'package:gcw_core/domain/enigma/wheels.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Texte aller Abschnitte des Ergebnisses.
Future<List<String>> _run(String tool, Map<String, Object> values) async =>
    switch (await runOk(tool, values)) {
      SectionsOutput(:final sections) => [
        for (final section in sections)
          switch (section.output) {
            TextOutput(:final value) => value,
            TableOutput(:final rows) => rows.map((r) => r.join(' ')).join('\n'),
            final output => output.display,
          },
      ],
      TableOutput(:final rows) => [rows.map((r) => r.join(' ')).join('\n')],
      final output => [(output as TextOutput).value],
    };

/// Funkspruch von U 264 vom 25.11.1942, mit einer M4 verschlüsselt.
const _u264 = {
  'rotor1': 'beta',
  'rotor2': 'ii',
  'rotor3': 'iv',
  'rotor4': 'i',
  'rings': 'AAAV',
  'positions': 'VJNA',
  'reflector': 'b_thin',
  'plugboard': 'AT BL DF GJ HM NW OP QY RZ VX',
};

const _book = 'Es war einmal\nein König.\n\nEr hatte 3 Töchter,\ndie sangen';

void main() {
  group('Enigma', () {
    test('Die Verdrahtung ist vollständig', () {
      const az = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
      for (final wiring in [
        for (final wheel in enigmaRotors.values) wheel.wiring,
        for (final wheel in enigmaReflectors.values) wheel.wiring,
        ...enigmaEntryWheels.values,
      ]) {
        expect((wiring.split('')..sort()).join(), az);
      }
      for (final MapEntry(:key, :value) in enigmaReflectors.entries) {
        for (var i = 0; i < 26; i++) {
          final other = az.indexOf(value.wiring[i]);
          expect(other, isNot(i), reason: key);
          expect(value.wiring[other], az[i], reason: key);
        }
      }
    });

    test('Funkspruch von U 264 (M4)', () async {
      final result = await _run('enigma', {
        ..._u264,
        'input': 'NCZW VUSX PNYM INHZ XMQX SFWX WLKJ AHSH NMCO CCAK UQPM KCSM',
      });
      expect(result.first, 'VONVONJLOOKSJHFFTTTEINSEINSDREIZWOYYQNNSNEUNINHA');
    });

    test('Spruchschlüssel am Anfang wird benutzt (Enigma-Geocoin)', () async {
      final result = await _run('enigma', {
        'input':
            'SJDSF TTVWB ZXPDU MYUCR NPLNO QDURZ LAVGX OGURQ IORHN RDKMA '
            'IKVUV CXBSH DELVX IIEHC RMJPQ WJIAN TPWNK DRGPB BEKPS PDCZB '
            'NTFKU WBY',
        'rotor2': 'i',
        'rotor3': 'vi',
        'rotor4': 'iii',
        'rings': 'FUE',
        'positions': 'EGC',
        'reflector': 'c',
        'plugboard': 'ws rf zh bu dc gn jm ae',
      });
      expect(result[0], startsWith('GEOGEOCTYQL'));
      expect(result[1], 'EKG');
      expect(result[2], 'GEO');
      expect(result[3], startsWith('CONGRATULATIONYOUHAVEDECRYPT'));
      expect(result[4], 'GIM');
    });

    /// Walzenstellungen nach je einem Buchstaben.
    Future<List<String>> steps(Map<String, Object> values, int count) async => [
      for (var i = 1; i <= count; i++)
        (await _run('enigma', {...values, 'input': 'X' * i}))[1],
    ];

    test('Doppelschritt der mittleren Walze', () async {
      expect(await steps({'positions': 'ADU'}, 4), [
        'ADV',
        'AEW',
        'BFX',
        'BFY',
      ]);
    });

    test('Die Kerbe der linken Walze wirkt nicht', () async {
      // Walze I links steht mit Q auf ihrer Kerbe.
      expect(await steps({'positions': 'QAA'}, 3), ['QAB', 'QAC', 'QAD']);
    });

    test('Griechische Walzen drehen sich nie', () async {
      // II steht mit E auf der Kerbe, IV mit J auch.
      final result = await steps({..._u264, 'positions': 'VEJA'}, 2);
      expect(result, everyElement(startsWith('V')));
      expect(result.first, 'VFKB');
    });

    test('Modell G: Zahnräder, die Umkehrwalze dreht mit', () async {
      final values = {
        'rotor2': 'g_i',
        'rotor3': 'g_ii',
        'rotor4': 'g_iii',
        'reflector': 'g',
        'entry': 'qwertzu',
        'positions': 'AAA',
      };
      final result = await _run('enigma', {...values, 'input': 'X'});
      expect(result[1], 'BBB');
      expect(result[2], 'B');
      // Auf B hat die rechte Walze keine Kerbe.
      expect(await steps({...values, 'positions': 'AAB'}, 1), ['AAC']);
    });

    test('Eintrittswalze: Taste Q liegt an Kontakt A', () async {
      // Ohne Umkehrwalze sieht man den Kontakt nach einer Walze.
      final settings = {
        'rotor2': 'none',
        'rotor3': 'none',
        'rings': 'A',
        'positions': 'A',
        'reflector': 'none',
      };
      final plain = await _run('enigma', {...settings, 'input': 'A'});
      final wired = await _run('enigma', {
        ...settings,
        'input': 'Q',
        'entry': 'qwertzu',
      });
      expect(wired.first, plain.first);
    });

    test('Jede Maschine entschlüsselt sich selbst', () async {
      const text = 'DASPFERDFRISSTKEINENGURKENSALAT';
      for (final rotor in enigmaRotors.keys) {
        for (final entry in ['abc', ...enigmaEntryWheels.keys]) {
          final values = {
            'rotor2': 'ii',
            'rotor3': rotor,
            'rotor4': rotor,
            'rings': 'CGT',
            'positions': 'ZQM',
            'entry': entry,
            'reflector': 't',
            'plugboard': 'QA',
          };
          final code = await _run('enigma', {...values, 'input': text});
          final back = await _run('enigma', {...values, 'input': code.first});
          expect(back.first, text, reason: '$rotor $entry');
        }
      }
    });

    test('Fehler nennen das Feld', () async {
      for (final (values, code, field) in [
        ({'rings': 'AA'}, 'error_enigma_setting', 'rings'),
        ({'positions': 'AAAA'}, 'error_enigma_setting', 'positions'),
        (
          {'reflector_position': ''},
          'error_enigma_setting',
          'reflector_position',
        ),
        ({'plugboard': 'AB BC'}, 'error_enigma_plugboard', 'plugboard'),
        ({'plugboard': 'ABC'}, 'error_enigma_plugboard', 'plugboard'),
        (
          {'rotor2': 'none', 'rotor3': 'none', 'rotor4': 'none'},
          'error_enigma_no_rotor',
          'rotor4',
        ),
      ]) {
        final error = await runErr('enigma', {'input': 'A', ...values});
        expect(error.code, code);
        expect(error.fields['field'], field);
      }
    });
  });

  group('NEMA', () {
    test('Beispiele des Crypto Museums', () async {
      // cryptomuseum.com/crypto/nema/files/nema_example_1.pdf und _2.pdf
      for (final (wheels, start, code) in [
        ('12-A 13-B 14-C 15-D', 'AICUGKXOSY', 'DNOQO TBKXB CNMKB CMWTX'),
        ('18-B 12-C 17-F 14-E', 'EJTJIPQEQZ', 'EMLAP PNHGY IXJXS JLUSX'),
      ]) {
        final values = {'model': 'oper', 'wheels': wheels, 'start': start};
        final encoded = await _run('nema', {
          ...values,
          'input': 'BRIDGEY146XDESTROYED',
        });
        expect(encoded.first, code);
        final decoded = await _run('nema', {...values, 'input': code});
        expect(decoded.first, 'BRIDG EYQRZ XDEST ROYED');
        // Das Y in DESTROYED liest das Tool auch als „jetzt Ziffern“.
        expect(decoded.last, 'BRIDGE146DESTRO3D');
      }
    });

    test('Schulungsmaschine, Wert der alten App', () async {
      final result = await _run('nema', {'input': 'hallo gc wizard'});
      expect(result.first, 'WUZJY AVBLJ KXJ');
    });

    test('Falsche Schlüssel', () async {
      for (final wheels in [
        '16-A 16-B 20-C 21-D',
        '12-A 19-B 20-C 21-D',
        'A-16 19-B 20-C 21-D',
        '16-A',
      ]) {
        final error = await runErr('nema', {'input': 'A', 'wheels': wheels});
        expect(error.code, 'error_nema_wheels');
      }
      final error = await runErr('nema', {'input': 'A', 'start': 'ABC'});
      expect(error.code, 'error_nema_start');
    });
  });

  group('Buchchiffre', () {
    Future<String> decode(String format, String input, [bool first = false]) =>
        _run('book_cipher', {
          'mode': 'decode',
          'book': _book,
          'units': format,
          'input': input,
          'first_letter': first,
        }).then((sections) => sections.single);

    test('Positionen lesen', () async {
      expect(await decode('row_word_char', '1.3.2 2-2-1 4 1 1'), 'IKD');
      expect(await decode('section_row_word', '2 2 2'), 'SANGEN');
      expect(await decode('row_word', '3 2 1 1', true), 'HE');
      expect(await decode('word', '3'), 'EINMAL');
      expect(await decode('row_char', '1 4'), 'W');
      expect(await decode('section_char', '2 1'), 'E');
      expect(await decode('char', '1 2 999'), 'ES□');
    });

    test('Verschlüsseln trifft den Text', () async {
      for (final (format, first) in [
        ('row_word_char', false),
        ('section_row_word_char', false),
        ('word_char', true),
        ('word', true),
        ('char', false),
      ]) {
        for (final seed in [1, 2, 3]) {
          final code = await _run('book_cipher', {
            'mode': 'encode',
            'book': _book,
            'units': format,
            'first_letter': first,
            'seed': seed,
            'input': 'WEDTH',
          });
          expect(await decode(format, code.first, first), 'WEDTH');
        }
      }
    });

    test('Wörter suchen nennt alle Stellen, Unbekanntes ein ?', () async {
      final result = await _run('book_cipher', {
        'mode': 'encode',
        'book': '$_book er',
        'units': 'section_row_word',
        'seed': 1,
        'input': 'ER fehlt',
      });
      expect(result, ['2.1.1 2.2.3\n?']);
    });

    test('Ohne Buch kommt ein Fehler', () async {
      final error = await runErr('book_cipher', {
        'mode': 'decode',
        'input': '1',
      });
      expect(error.fields['field'], 'book');
    });
  });

  test('Ersetzen', () async {
    Future<List<String>> run(String rules, {bool caseSensitive = false}) =>
        _run('substitution', {
          'input': 'ABcb=A',
          'rules': rules,
          'case_sensitive': caseSensitive,
        });
    expect(await run('A=1\nBC=x\n\nA=2'), ['1XB=1']);
    expect(await run('A=a\nb=\n==:', caseSensitive: true), ['aBc:a']);
    final error = await runErr('substitution', {'input': 'A', 'rules': 'AB'});
    expect(error.code, 'error_substitution_rule');
  });

  test('ASCII und Unicode', () async {
    Future<String> run(
      String mode,
      String input, [
      Map<String, Object>? more,
    ]) => _run('asciivalues', {
      'mode': mode,
      'input': input,
      ...?more,
    }).then((sections) => sections.first);
    expect(await run('encode', '6Aä'), '54 65 228');
    expect(await run('encode', 'A', {'base': '2', 'digits': 8}), '01000001');
    expect(await run('decode', '228, 246'), 'äö');
    expect(await run('decode', '195 164'), 'ä');
    expect(await run('decode', '8364 128512'), '€😀');
    expect(await run('decode', '4142 43', {'base': '16', 'digits': 2}), 'ABC');
    expect(await run('encode', 'z', {'base': '16'}), '7A');
  });

  test('UPC-A', () async {
    const digits = '640509040147';
    final code = await _run('universalproductcode', {
      'mode': 'encode',
      'input': digits,
    });
    expect(code, [
      '111411323211123132113112321111323211222111321312',
      '9111111411323211123132113112111113211113232112221113213121119',
      '00000000010101011110100011000110101100010001101000101101010111001010'
          '111001110010110011010111001000100101000000000',
    ]);
    for (final input in [...code, code.last.substring(9), '${code.last}00']) {
      expect(
        await _run('universalproductcode', {'mode': 'decode', 'input': input}),
        [digits],
      );
    }
    final error = await runErr('universalproductcode', {
      'mode': 'decode',
      'input': '1111',
    });
    expect(error.code, 'error_upc_invalid');
  });

  test('Zeichen zählen', () async {
    expect(
      await _run('textanalysis', {'input': 'Ab a-b 1😀\n', 'sort': 'count'}),
      [
        '3',
        '10',
        '8',
        'SP ␣ U+0020 2 20.00\nb 2 20.00\nLF ↵ U+000A 1 10.00\n'
            '- 1 10.00\n1 1 10.00\nA 1 10.00\na 1 10.00\n😀 1 10.00',
      ],
    );
    final grouped = await _run('textanalysis', {
      'input': 'Aa1',
      'case_sensitive': false,
      'grouped': true,
      'groups': ['letters'],
    });
    expect(grouped, ['1', '2', '1', 'A 2 100.00 100.00\nΣ 1 2 100.00 100.00']);
  });

  test('Buchstabenhäufigkeit', () async {
    final result = await _run('textanalysis_letterfrequencies', {
      'input': 'xxx yy!z',
      'language': 'de',
    });
    expect(result.first, startsWith('X 3 50.00 E 16.40\nY 2 33.33 N 9.78'));
    expect(result.last, 'X=E\nY=N\nZ=S');
    final aligned = await _run('textanalysis_letterfrequencies', {
      'input': 'ße',
      'language': 'de',
      'sort': 'alphabet',
    });
    expect(aligned, ['E 1 50.00 16.40\nẞ 1 50.00 0.31']);
    final empty = await _run('textanalysis_letterfrequencies', {'input': ''});
    expect(empty.first, startsWith('E 12.702\nT 9.056'));
  });
}
