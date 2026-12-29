// Morse, Morbit, Pollux, Kennys Code, Houdini, Text auf dem Kopf und Zalgo.
// Die Tabellen stammen aus den Tests der alten App.
import 'package:gcw_core/domain/morse/morse.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<List<String>> _run(
  String tool,
  String mode,
  String input, [
  Map<String, Object> values = const {},
]) async =>
    switch (await runOk(tool, {...values, 'mode': mode, 'input': input})) {
      SectionsOutput(:final sections) => [
        for (final section in sections) (section.output as TextOutput).value,
      ],
      final output => [(output as TextOutput).value],
    };

/// Klartext, Schlüssel, Geheimtext.
const _morbit = [
  ('A', 'hamsterad', '1'),
  ('ABC', 'hamsterad', '12568 8'),
  ('Halle meine Entchen', 'hamsterad', '55741 57866 24652 66726 48875 668'),
  ('.', 'hamsterad', '111'),
  ('Ab 0.', 'hamsterad', '12562 99788 4'),
  ('ABC', 'neuschwanstein', '31587 7'),
  ('ABC', 'a', '28134 4'),
  ('ABC', '', '28134 4'),
];

/// Richtung, Eingabe, Schlüssel, Groß- und Kleinschreibung, Ergebnis.
const _kenny = [
  ('encode', 'A', 'm p f', false, 'mmm'),
  ('encode', 'A', 'm p f', false, 'mmm'),
  ('encode', 'AbcZ', 'm p f', false, 'mmmmmpmmfffp'),
  ('encode', 'AbcZ', 'ma pbd f1', false, 'mamamamamapbdmamaf1f1f1pbd'),
  (
    'encode',
    'Nein noch nicht',
    'm p f',
    false,
    'pppmppmffppp pppppfmmfmfp pppmffmmfmfpfmp',
  ),
  (
    'encode',
    'Nein noch nicht',
    'mfg ps fd1',
    false,
    'pspspsmfgpspsmfgfd1fd1pspsps pspspspspsfd1mfgmfgfd1mfgfd1ps pspspsmfgfd1fd1mfgmfgfd1mfgfd1psfd1mfgps',
  ),
  ('encode', '1', 'm p f', false, '1'),
  ('encode', 'A1', 'm p f', false, 'mmm1'),
  ('encode', 'A', 'm p f', true, 'Mmm'),
  ('encode', 'A', 'm p f', true, 'Mmm'),
  ('encode', 'AbcZ', 'm p f', true, 'MmmmmpmmfFfp'),
  ('encode', 'AbcZ', 'ma pbd f1', true, 'Mamamamamapbdmamaf1F1f1pbd'),
  (
    'encode',
    'Nein noch nicht',
    'm p f',
    true,
    'Pppmppmffppp pppppfmmfmfp pppmffmmfmfpfmp',
  ),
  (
    'encode',
    'Nein noch nicht',
    'mfg ps fd1',
    true,
    'Pspspsmfgpspsmfgfd1fd1pspsps pspspspspsfd1mfgmfgfd1mfgfd1ps pspspsmfgfd1fd1mfgmfgfd1mfgfd1psfd1mfgps',
  ),
  ('encode', '1', 'm p f', true, '1'),
  ('encode', 'A1', 'm p f', true, 'Mmm1'),
  (
    'encode',
    'ß This is a test',
    'm p f',
    false,
    'fmmfmm fmpmfpmfffmm mfffmm mmm fmpmppfmmfmp',
  ),
  (
    'encode',
    'ß This is a test',
    'm p f',
    true,
    'fmmfmm Fmpmfpmfffmm mfffmm mmm fmpmppfmmfmp',
  ),
  ('decode', 'mmm', 'm p f', true, 'a'),
  ('decode', 'mmm', 'm p f', true, 'a'),
  ('decode', 'm', 'm p f', true, 'm'),
  ('decode', 'mm', 'm p f', true, 'mm'),
  ('decode', 'mmmp', 'm p f', true, 'ap'),
  ('decode', 'mmmpp', 'm p f', true, 'app'),
  ('decode', 'mmmppp', 'm p f', true, 'an'),
  ('decode', 'f', 'm p f', true, 'f'),
  ('decode', 'ff', 'm p f', true, 'ff'),
  ('decode', 'fff', 'm p f', true, 'fff'),
  ('decode', 'ma', 'm p f', true, 'ma'),
  ('decode', 'mam', 'm p f', true, 'mam'),
  ('decode', 'mamm', 'm p f', true, 'mamm'),
  ('decode', 'mammm', 'm p f', true, 'maa'),
  ('decode', 'm111mmm', 'm p f', true, 'm111a'),
  ('decode', 'M', 'm p f', true, 'M'),
  ('decode', 'MM', 'm p f', true, 'MM'),
  ('decode', 'Mmm', 'm p f', true, 'A'),
  ('decode', 'MMm', 'm p f', true, 'A'),
  ('decode', 'MMM', 'm p f', true, 'A'),
  ('decode', 'mmM', 'm p f', true, 'a'),
  ('decode', 'mMm', 'm p f', true, 'a'),
  ('decode', 'mMM', 'm p f', true, 'a'),
  ('decode', 'Mamama', 'ma p f', true, 'A'),
  ('decode', 'MaMama', 'ma p f', true, 'A'),
  ('decode', 'MaMAMa', 'ma p f', true, 'A'),
  ('decode', 'MAMaMa', 'ma p f', true, 'A'),
  ('decode', 'mamaMa', 'ma p f', true, 'a'),
  ('decode', 'maMama', 'ma p f', true, 'a'),
  ('decode', 'maMaMa', 'ma p f', true, 'a'),
  ('decode', 'mAMaMa', 'ma p f', true, 'a'),
  ('decode', 'mAMAMA', 'ma p f', true, 'a'),
  ('decode', 'mmmP', 'm p f', true, 'aP'),
  ('decode', 'Mmmpp', 'm p f', true, 'App'),
  ('decode', 'mmmPpp', 'm p f', true, 'aN'),
  ('decode', 'mmmpPp', 'm p f', true, 'an'),
  ('decode', 'F', 'm p f', true, 'F'),
  ('decode', 'FF', 'm p f', true, 'FF'),
  ('decode', 'FFF', 'm p f', true, 'FFF'),
  ('decode', 'mA', 'm p f', true, 'mA'),
  ('decode', 'mAm', 'm p f', true, 'mAm'),
  ('decode', 'maMm', 'm p f', true, 'maMm'),
  ('decode', 'maMmm', 'm p f', true, 'maA'),
  ('decode', 'M111mmm', 'm p f', true, 'M111a'),
  ('decode', 'mmmmmpmmfffp', 'm p f', true, 'abcz'),
  ('decode', 'MamamaMamapbdmamaf1f1f1pbd', 'ma pbd f1', true, 'ABcz'),
  ('decode', 'MAMAmAMamapbdmAMaf1f1f1pbD', 'ma pbd f1', true, 'ABcz'),
  (
    'decode',
    'pppmppmffppp pppppfmmfmfp pppmffmmfmfpfmp',
    'm p f',
    true,
    'nein noch nicht',
  ),
  (
    'decode',
    'pspspsmfgpspsmfgfd1fd1pspsps pspspspspsfd1mfgmfgfd1mfgfd1ps Pspspsmfgfd1fd1mfgmfgfd1mfgfd1psfd1mfgps',
    'mfg ps fd1',
    true,
    'nein noch Nicht',
  ),
  (
    'decode',
    'Pmpmppppppppffm Mmfppfmpmmpp mmmfmfmmfmfp fmmmmfmfpppfppp mpmpffmffppp?',
    'm p f',
    true,
    'Kenny Code auch schon drin?',
  ),
  ('decode', 'Mmmas', 'm p f', true, 'Aas'),
  ('decode', 'mMmmas', 'm p f', true, 'amas'),
  ('decode', 'MpfaPff', 'm p f', true, 'FaR'),
  ('decode', 'MpfAPFf', 'm p f', true, 'FAR'),
  ('decode', 'Mfmfmffmp mfmmppppmmmmmmfmfpfmp!', 'm p f', true, 'Gut gemacht!'),
  ('decode', 'Mmm', 'm p f', false, 'A'),
  ('decode', 'mmm', 'm p f', false, 'A'),
  ('decode', 'm', 'm p f', false, 'M'),
  ('decode', 'mm', 'm p f', false, 'MM'),
  ('decode', 'mmm', 'm p f', false, 'A'),
  ('decode', 'mmmp', 'm p f', false, 'AP'),
  ('decode', 'mmmPp', 'm p f', false, 'APP'),
  ('decode', 'mmMPpp', 'm p f', false, 'AN'),
  ('decode', 'f', 'm p f', false, 'F'),
  ('decode', 'FF', 'm p f', false, 'FF'),
  ('decode', 'Fff', 'm p f', false, 'FFF'),
  ('decode', 'ma', 'm p f', false, 'MA'),
  ('decode', 'mam', 'm p f', false, 'MAM'),
  ('decode', 'mamm', 'm p f', false, 'MAMM'),
  ('decode', 'mammm', 'm p f', false, 'MAA'),
  ('decode', 'm111mMM', 'm p f', false, 'M111A'),
  ('decode', 'mmmmmpmMFffp', 'm p f', false, 'ABCZ'),
  ('decode', 'mamamamaMApbdmamaF1f1f1pbd', 'ma pbd f1', false, 'ABCZ'),
  (
    'decode',
    'pppmppmffppp pppppfmmfmfp ppPMffmmfmfPFMp',
    'm p f',
    false,
    'NEIN NOCH NICHT',
  ),
  (
    'decode',
    'pspspsmfgpspsmfgfd1fd1pspsps pspspspspsfd1mfgmfgfd1mfgfd1ps pspspsmfgfd1fd1mfgmfgfd1mfgfd1psfd1mfgps',
    'mfg ps fd1',
    false,
    'NEIN NOCH NICHT',
  ),
  (
    'decode',
    'pmpmppppppppffm mmfppfmpmmpp mmmfmfmmfmfp fmmmmfmfpppfppp mpmpffmffppp?',
    'm p f',
    false,
    'KENNY CODE AUCH SCHON DRIN?',
  ),
  ('decode', 'mmmas', 'm p f', false, 'AAS'),
  ('decode', 'mmmmas', 'm p f', false, 'AMAS'),
  ('decode', 'Mpfapff', 'm p f', false, 'FAR'),
  (
    'decode',
    'MfmFmffmp mfmmppppmmmmmmfmfpfmp!',
    'm p f',
    false,
    'GUT GEMACHT!',
  ),
  (
    'decode',
    'ß Fmpmfpmfffmm mfffmm mmm fmpmppfmmfmp',
    'm p f',
    false,
    'ß THIS IS A TEST',
  ),
  (
    'decode',
    'ß Fmpmfpmfffmm mfffmm mmm fmpmppfmmfmp',
    'm p f',
    true,
    'ß This is a test',
  ),
];

void main() {
  group('Morse', () {
    for (final (code, plain, morse) in const [
      ('itu', 'SOS', '... --- ...'),
      ('itu', 'ABC DEF', '.- -... -.-. | -.. . ..-.'),
      ('itu', 'Äß.-_@"', '.-.- ...--.. .-.-.- -....- ..--.- .--.-. .-..-.'),
      ('gerke', 'SOS', '... .-... ...'),
      ('gerke', 'Ä Ö Ü', '.-.- | ---. | ..--'),
      ('vail1844', 'SOS', '... .~. ...'),
      ('vail1844', 'JULI & 0', '-.-. ..- – .. | .~... | ―'),
    ]) {
      test('$code $plain', () async {
        final encoded = await _run('morse', 'encode', plain, {'code': code});
        expect(
          encoded.first.replaceAll('\u2003', ' ').replaceAll('\u202F', '~'),
          morse,
        );
        for (final input in [encoded.first, morse]) {
          expect(
            (await _run('morse', 'decode', input, {'code': code})).first,
            plain == 'Äß.-_@"' ? plain : plain.toUpperCase(),
          );
        }
      });
    }

    test('Steinheil: hohe und tiefe Punkte, Buchstabe vor Ziffer', () async {
      const values = {'code': 'steinheil'};
      final encoded = await _run('morse', 'encode', 'SOS', values);
      expect(encoded.first.replaceAll('\u2003', ' '), '..·· ... ..··');
      expect(await _run('morse', 'decode', encoded.first, values), [
        'SOS',
        '... = O / 0',
      ]);
    });

    test('1838: mehrdeutige Codes', () async {
      expect(
        await _run('morse', 'decode', '... – -. . -...', {
          'code': 'patent1838',
        }),
        ['ALNE8', '... = A / 3\n-. = N / 6\n. = E / 1'],
      );
    });

    test('andere Punkte und Striche, unbekannte Codes', () async {
      expect(await _run('morse', 'decode', '•• —/·−'), ['IT A']);
      expect(await _run('morse', 'decode', '.-AB58-...    -.-. |x-..@.'), [
        'ABC DE',
      ]);
      expect(await _run('morse', 'decode', '.-.-.-.-.-'), ['□']);
    });

    test(
      'Anzeige bricht nicht in einem Zeichen um, Kopie ohne Zusatz',
      () async {
        final output = await runOk('morse', {'mode': 'encode', 'input': 'M'});
        expect(output.copy, '--');
        expect(output.display, contains('\u2060'));
        expect(await _run('morse', 'decode', output.display), ['M']);
      },
    );

    test('Zeichen ohne Code hinterlassen keine Lücke', () async {
      expect(await _run('morse', 'encode', ' a*b\n c '), [
        '.-\u2003-...\u2003|\u2003-.-.',
      ]);
      expect(morseSignals('A*B C'), '.- -...  -.-.');
    });
  });

  for (final (plain, key, cipher) in _morbit) {
    test('Morbit $plain $key', () async {
      expect(await _run('morbit', 'encode', plain, {'key': key}), [cipher]);
      expect(await _run('morbit', 'decode', cipher, {'key': key}), [
        plain.toUpperCase(),
      ]);
    });
  }

  group('Pollux', () {
    const key = {'key': '.X--·.- .‒'};
    for (final (input, expected) in const [
      ('52', 'A'),
      ('3548', 'B'),
      ('99333', '0'),
      ('42438 6', '.'),
      ('82134 50732 32918 60683', 'AB0.'),
      ('A531904579X2329b§1898309', 'AB0.'),
      ('52173', 'A T'),
    ]) {
      test('decode $input', () async {
        expect(await _run('pollux', 'decode', input, key), [expected]);
      });
    }

    test('Hin und zurück mit Wortlücken', () async {
      final ciphers = <String>{};
      for (var seed = 1; seed <= 20; seed++) {
        final cipher = await _run('pollux', 'encode', 'Final am See', {
          ...key,
          'seed': seed,
        });
        ciphers.add(cipher.first);
        expect(await _run('pollux', 'decode', cipher.first, key), [
          'FINAL AM SEE',
        ]);
      }
      expect(ciphers.length, greaterThan(15));
    });

    test('Fehler', () async {
      for (final (key, input, code) in const [
        ('--X', '1', 'error_pollux_dot'),
        ('..X', '1', 'error_pollux_dash'),
        ('.-', '1', 'error_pollux_space'),
        ('.-X', '3', 'error_pollux_digit'),
      ]) {
        final error = await runErr('pollux', {
          'mode': 'decode',
          'input': input,
          'key': key,
        });
        expect(error.code, code);
      }
    });
  });

  for (final (mode, input, keys, caseSensitive, expected) in _kenny) {
    test('Kenny $mode $input $keys $caseSensitive', () async {
      final [key1, key2, key3] = keys.split(' ');
      expect(
        await _run('kenny', mode, input, {
          'key1': key1,
          'key2': key2,
          'key3': key3,
          'case_sensitive': caseSensitive,
        }),
        [expected],
      );
    });
  }

  test(
    'Kenny: Unvollständiges bleibt, doppelte Schlüssel sind Fehler',
    () async {
      expect(await _run('kenny', 'decode', 'fPx ßPP'), ['fPx ßPP']);
      final error = await runErr('kenny', {
        'mode': 'decode',
        'input': 'mmm',
        'key2': 'M',
      });
      expect(error.code, 'error_kenny_key');
    },
  );

  group('Houdini', () {
    for (final (mode, target, input, expected) in const [
      ('decode', 'numbers', 'BE QUICK SAY PRAY QUICKLY', ['0318', '10318']),
      ('decode', 'numbers', 'ABC QUICK 1023 PRAYXYZ', ['ABCQUICK10231XYZ']),
      ('decode', 'letters', 'BE QUICK SAY PRAY QUICKLY', ['JCAH']),
      ('encode', 'numbers', '0318', ['BE QUICK SAY PRAY QUICKLY']),
      (
        'encode',
        'numbers',
        '10318',
        ['PRAY BE QUICK SAY PRAY QUICKLY', 'BE QUICK SAY PRAY QUICKLY'],
      ),
      ('encode', 'letters', 'jcah', ['BE QUICK SAY PRAY QUICKLY']),
      (
        'encode',
        'letters',
        'ABCQUICK1023AXYZ',
        ['PRAY ANSWER SAY QULOOK SAY K1023PRAY XYZ'],
      ),
    ]) {
      test('$mode $target $input', () async {
        expect(
          await _run('houdini', mode, input, {'target': target}),
          expected,
        );
      });
    }
  });

  test('Text auf dem Kopf', () async {
    for (final (plain, flipped) in const [
      ('0123456789', '68L9ဌ߈Ɛζ⇂0'),
      ('abcdefghijklmnopqrstuvwxyz', 'zʎxʍʌnʇsɹbdouɯlʞſ̣!ɥᵷɟǝpɔqɐ'),
      ('ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'Z⅄XMɅՈꞱSꓤꝹԀONꟽ⅂ꓘꓩIH⅁ℲƎꓷƆꓭⱯ'),
      ("Ist's (hier), ok? 😀", "😀 ¿ʞo '(ɹǝ!ɥ) s,ʇsI"),
    ]) {
      expect(await _run('upsidedown', 'encode', plain), [flipped]);
      expect(await _run('upsidedown', 'decode', flipped), [plain]);
    }
  });

  test('Zalgo', () async {
    final text = (await _run('zalgo_text', 'encode', 'Hä 😀', {
      'intensity': 10,
      'seed': 1,
    })).first;
    expect(text.runes, hasLength(4 * 11));
    expect(text, startsWith('H'));
    expect(await _run('zalgo_text', 'decode', text), ['Hä 😀']);
    expect(await _run('zalgo_text', 'decode', 'a\u1ab0b\u1dc0c\u20d0'), [
      'abc',
    ]);
  });
}
