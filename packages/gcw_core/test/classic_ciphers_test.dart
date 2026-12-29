// Klassische Chiffren: Kamasutra, Porta, Ragbaby, Skytale, Jägerzaun, Rückwärts,
// Echo und Chaocipher. Die Tabellen stammen aus den Tests der alten App.
import 'package:gcw_core/domain/transposition/transposition.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Tool → Einstellungen, Richtung, Eingabe, Ergebnis.
const _cases = <String, List<(Map<String, Object>, String, String, String)>>{
  'kamasutra': [
    ({'alphabet': 'custom', 'custom_alphabet': 'A'}, 'encode', 'ABC', 'ABC'),
    ({'alphabet': 'custom', 'custom_alphabet': 'AB'}, 'encode', 'ABC', 'BAC'),
    ({'alphabet': 'custom', 'custom_alphabet': 'ABC'}, 'encode', 'ABC', 'BAC'),
    (
      {'alphabet': 'custom', 'custom_alphabet': 'ABC'},
      'encode',
      'ABCD',
      'BACD',
    ),
    (
      {'alphabet': 'custom', 'custom_alphabet': 'ABCD'},
      'encode',
      'ABCD',
      'CDAB',
    ),
    ({'alphabet': 'custom', 'custom_alphabet': 'ab'}, 'encode', 'ABC', 'BAC'),
    (
      {'alphabet': 'custom', 'custom_alphabet': 'abcd'},
      'encode',
      'ABCD',
      'CDAB',
    ),
    ({'alphabet': 'custom', 'custom_alphabet': 'AB'}, 'encode', 'abc', 'bac'),
    (
      {'alphabet': 'custom', 'custom_alphabet': 'ABCD'},
      'encode',
      'abcd',
      'cdab',
    ),
    (
      {'alphabet': 'custom', 'custom_alphabet': 'ABCDEFGH'},
      'encode',
      'abcd123XYZA',
      'efgh123XYZE',
    ),
  ],
  'porta': [
    (
      {'key': 'kingarthur', 'alphabet': '26', 'table': 'reverse'},
      'encode',
      'Defend the eastwall of the castle',
      'VVYUAYKXOZSBAGNTULPLZVVQFLUU',
    ),
    (
      {'key': 'kingarthur', 'alphabet': '26', 'table': 'reverse'},
      'encode',
      'VVYUAYKXOZSBAGNTULPLZVVQFLUU',
      'DEFENDTHEEASTWALLOFTHECASTLE',
    ),
    (
      {'key': 'acier', 'alphabet': '26', 'table': 'original'},
      'encode',
      'chiffredeporta',
      'PTRQXEQZPKBFKY',
    ),
    (
      {'key': 'ABCDEFG', 'alphabet': '26', 'table': 'original'},
      'encode',
      'ABCDEFG',
      'NOOPPQQ',
    ),
  ],
  'ragbaby': [
    (
      {'key': 'secretword', 'alphabet': '24'},
      'encode',
      'The quick brown fox jumps.',
      'Wkt vzndu hdggs kgg pczcb.',
    ),
    (
      {'key': 'secretword', 'alphabet': '26'},
      'encode',
      'The quick brown fox jumps!',
      'Wjt vymdu hdggz jgr peyeb!',
    ),
    (
      {'key': 'secretword', 'alphabet': '36'},
      'encode',
      '34 quick brown foxes?',
      '46 vymdu hdggz jg3aa?',
    ),
    (
      {'key': '', 'alphabet': '24'},
      'encode',
      'BEI GRABTHARS HAMMER',
      'CGM IUEGAPIBD LERSMA',
    ),
    (
      {'key': 'grabtharä', 'alphabet': '26'},
      'encode',
      'du wirst gerächt werden',
      'ew ylhyi bkcäkkk gldmoy',
    ),
    (
      {'key': 'secretword', 'alphabet': '24'},
      'decode',
      'Wkt vzndu hdggs kgc.',
      'The quick brown fou.',
    ),
    (
      {'key': 'secretword', 'alphabet': '26'},
      'decode',
      'Wjt vymdu hdggz jgr peyeb!',
      'The quick brown fox jumps!',
    ),
    (
      {'key': 'secretword', 'alphabet': '36'},
      'decode',
      '46 vymdu hdggz jg3aa?',
      '34 quick brown foXes?',
    ),
    (
      {'key': '', 'alphabet': '24'},
      'decode',
      'CGM IUEGAPIBD LERSMA',
      'BEI GRABTHARS HAMMER',
    ),
    (
      {'key': 'fedcba', 'alphabet': '26'},
      'decode',
      'CW YLVXZ JAWÄJOE FGXJJW.',
      'DU WIRST GERÄCHT WERDEN.',
    ),
  ],
  'railfence': [
    (
      {'key': 4, 'offset': 0, 'password': ''},
      'encode',
      'DIESISTEINEGEHEIMEBOTSCHAFT',
      'DTEBAISEGHEOHFEIIEEMTCTSNIS',
    ),
    (
      {'key': 4, 'offset': 2, 'password': ''},
      'encode',
      'DIESISTEINEGEHEIMEBOTSCHAFT',
      'IEMCSSNGIESHDETIEEBTATIEHOF',
    ),
    (
      {'key': 4, 'offset': 0, 'password': 'KLAR'},
      'encode',
      'DIESISTEINEGEHEIMEBOTSCHAFT',
      'ISEGHEOHFEIIEEMTCTDTEBASNIS',
    ),
    (
      {'key': 4, 'offset': 2, 'password': 'KLAR'},
      'encode',
      'DIESISTEINEGEHEIMEBOTSCHAFT',
      'SSNGIESHDETIEEBTATIEMCIEHOF',
    ),
    (
      {'key': 4, 'offset': 0, 'password': ''},
      'decode',
      'DTEBAISEGHEOHFEIIEEMTCTSNIS',
      'DIESISTEINEGEHEIMEBOTSCHAFT',
    ),
    (
      {'key': 4, 'offset': 2, 'password': ''},
      'decode',
      'IEMCSSNGIESHDETIEEBTATIEHOF',
      'DIESISTEINEGEHEIMEBOTSCHAFT',
    ),
    (
      {'key': 4, 'offset': 0, 'password': 'KLAR'},
      'decode',
      'ISEGHEOHFEIIEEMTCTDTEBASNIS',
      'DIESISTEINEGEHEIMEBOTSCHAFT',
    ),
    (
      {'key': 4, 'offset': 2, 'password': 'KLAR'},
      'decode',
      'SSNGIESHDETIEEBTATIEMCIEHOF',
      'DIESISTEINEGEHEIMEBOTSCHAFT',
    ),
  ],
  'chao': [
    (
      {
        'plain_alphabet': 'custom',
        'plain_alphabet_custom': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
        'cipher_alphabet': 'custom',
        'cipher_alphabet_custom': 'ZYXWVUTSRQPONMLKJIHGFEDCBA',
      },
      'encode',
      'Hallo',
      'SAQSR',
    ),
    (
      {
        'plain_alphabet': 'custom',
        'plain_alphabet_custom': 'PTLNBQDEOYSFAVZKGJRIHWXUMC',
        'cipher_alphabet': 'custom',
        'cipher_alphabet_custom': 'HXUCZVAMDSLKPEFJRIGTWOBNYQ',
      },
      'encode',
      'WELLDONEISBETTERTHANWELLSAID',
      'OAHQHCNYNXTSZJRRHJBYHQKSOUJY',
    ),
    (
      {
        'plain_alphabet': 'custom',
        'plain_alphabet_custom': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
        'cipher_alphabet': 'custom',
        'cipher_alphabet_custom': 'ZYXWVUTSRQPONMLKJIHGFEDCBA',
      },
      'decode',
      'SAQSR',
      'HALLO',
    ),
    (
      {
        'plain_alphabet': 'custom',
        'plain_alphabet_custom': 'PTLNBQDEOYSFAVZKGJRIHWXUMC',
        'cipher_alphabet': 'custom',
        'cipher_alphabet_custom': 'HXUCZVAMDSLKPEFJRIGTWOBNYQ',
      },
      'decode',
      'OAHQHCNYNXTSZJRRHJBYHQKSOUJY',
      'WELLDONEISBETTERTHANWELLSAID',
    ),
  ],
};

/// Zeilen, Spalten, Breite, Richtung, Eingabe, Ergebnis.
const _transpositions = <(int?, int?, int, String, String, String)>[
  (0, null, 1, 'encode', 'ABC', 'ABC'),
  (1, null, 0, 'encode', 'ABC', 'ABC'),
  (1, null, 1, 'encode', 'ABC', 'ABC'),
  (3, null, 1, 'encode', 'ABC', 'ABC'),
  (3, 2, 1, 'encode', 'ABC', 'ACB'),
  (3, null, 1, 'encode', 'ABCDE', 'ACEBD'),
  (3, null, 1, 'encode', 'ABCDEFG', 'ADGBECF'),
  (3, null, 5, 'encode', 'ABCD', 'ABCD'),
  (3, null, 4, 'encode', 'ABCD', 'ABCD'),
  (3, null, 3, 'encode', 'ABCD', 'ABCD'),
  (null, 3, 1, 'encode', 'ABC', 'ABC'),
  (2, 3, 1, 'encode', 'ABC', 'ABC'),
  (2, 1, 1, 'encode', 'ABC', 'AB'),
  (null, 3, 1, 'encode', 'ABCDE', 'ADBEC'),
  (null, 3, 1, 'encode', 'ABCDEFG', 'ADGBECF'),
  (null, 3, 5, 'encode', 'ABCD', 'ABCD'),
  (null, 3, 4, 'encode', 'ABCD', 'ABCD'),
  (null, 3, 3, 'encode', 'ABCD', 'ABCD'),
  (3, 2, 1, 'encode', 'ABCDEFG', 'ACEBDF'),
  (3, 3, 1, 'encode', 'ABCDEFG', 'ADGBECF'),
  (3, 4, 1, 'encode', 'ABCDEFG', 'AEBFCGD'),
  (2, 3, 1, 'encode', 'ABCDEFG', 'ADBECF'),
  (4, 3, 1, 'encode', 'ABCDEFG', 'ADGBECF'),
  (3, null, 2, 'encode', 'ABCDEFGHIJKLMNO', 'ABGHMNCDIJOEFKL'),
  (3, 2, 2, 'encode', 'ABCDEFGHIJKLMNO', 'ABEFIJCDGHKL'),
  (3, 4, 2, 'encode', 'ABCDEFGHIJKLMNO', 'ABIJCDKLEFMNGHO'),
  (1, null, 3, 'encode', 'ABCDEFGHIJKLMNO', 'ABCDEFGHIJKLMNO'),
  (5, null, 1, 'encode', 'ABCDEFGHIJKLMNO', 'ADGJMBEHKNCFILO'),
  (5, null, 1, 'encode', 'ABCDEFGHIJKLMN', 'ADGJMBEHKNCFIL'),
  (5, null, 1, 'encode', 'ABCDEFGHIJKLM', 'ADGJMBEHKCFIL'),
  (5, null, 1, 'encode', 'ABCDEFGHIJKLMNOP', 'AEIMBFJNCGKODHLP'),
  (3, null, 3, 'encode', 'ABCDEFGHIJKLMNOPQRSTUVW', 'ABCJKLSTUDEFMNOVWGHIPQR'),
  (
    3,
    null,
    3,
    'encode',
    'ABCDEFGHIJKLMNOPQRSTUVWX',
    'ABCJKLSTUDEFMNOVWXGHIPQR',
  ),
  (
    3,
    null,
    3,
    'encode',
    'ABCDEFGHIJKLMNOPQRSTUVWXY',
    'ABCJKLSTUDEFMNOVWXGHIPQRY',
  ),
  (
    3,
    null,
    3,
    'encode',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZa',
    'ABCJKLSTUDEFMNOVWXGHIPQRYZa',
  ),
  (
    3,
    null,
    3,
    'encode',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZab',
    'ABCMNOYZaDEFPQRbGHISTUJKLVWX',
  ),
  (3, 4, 3, 'encode', 'ABCDEFGHIJKLMNOPQRSTUVW', 'ABCMNODEFPQRGHISTUJKLVW'),
  (3, 4, 3, 'encode', 'ABCDEFGHIJKLMNOPQRSTUVWX', 'ABCMNODEFPQRGHISTUJKLVWX'),
  (3, 4, 3, 'encode', 'ABCDEFGHIJKLMNOPQRSTUVWXY', 'ABCMNOYDEFPQRGHISTUJKLVWX'),
  (
    3,
    4,
    3,
    'encode',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZa',
    'ABCMNOYZaDEFPQRGHISTUJKLVWX',
  ),
  (
    3,
    4,
    3,
    'encode',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZab',
    'ABCMNOYZaDEFPQRbGHISTUJKLVWX',
  ),
  (0, 2, 1, 'encode', 'ABC', 'ACB'),
  (0, null, 1, 'decode', 'ABC', 'ABC'),
  (1, null, 0, 'decode', 'ABC', 'ABC'),
  (1, null, 1, 'decode', 'ABC', 'ABC'),
  (3, null, 1, 'decode', 'ABC', 'ABC'),
  (3, 2, 1, 'decode', 'ACB', 'ABC'),
  (3, null, 1, 'decode', 'ACEBD', 'ABCDE'),
  (3, null, 1, 'decode', 'ADGBECF', 'ABCDEFG'),
  (3, null, 5, 'decode', 'ABCD', 'ABCD'),
  (3, null, 4, 'decode', 'ABCD', 'ABCD'),
  (3, null, 3, 'decode', 'ABCD', 'ABCD'),
  (null, 3, 1, 'decode', 'ABC', 'ABC'),
  (2, 3, 1, 'decode', 'ABC', 'ABC'),
  (null, 3, 1, 'decode', 'ADBEC', 'ABCDE'),
  (null, 3, 1, 'decode', 'ADGBECF', 'ABCDEFG'),
  (null, 3, 5, 'decode', 'ABCD', 'ABCD'),
  (null, 3, 4, 'decode', 'ABCD', 'ABCD'),
  (null, 3, 3, 'decode', 'ABCD', 'ABCD'),
  (3, 2, 1, 'decode', 'ACEBDF', 'ABCDEF'),
  (3, 3, 1, 'decode', 'ADGBECF', 'ABCDEFG'),
  (3, 4, 1, 'decode', 'AEBFCGD', 'ABCDEFG'),
  (2, 3, 1, 'decode', 'ADBECF', 'ABCDEF'),
  (4, 3, 1, 'decode', 'ADGBECF', 'ABCDEFG'),
  (3, null, 2, 'decode', 'ABGHMNCDIJOEFKL', 'ABCDEFGHIJKLMNO'),
  (3, 2, 2, 'decode', 'ABEFIJCDGHKL', 'ABCDEFGHIJKL'),
  (3, 4, 2, 'decode', 'ABIJCDKLEFMNGHO', 'ABCDEFGHIJKLMNO'),
  (1, null, 3, 'decode', 'ABCDEFGHIJKLMNO', 'ABCDEFGHIJKLMNO'),
  (5, null, 1, 'decode', 'ADGJMBEHKNCFILO', 'ABCDEFGHIJKLMNO'),
  (5, null, 1, 'decode', 'ADGJMBEHKNCFIL', 'ABCDEFGHIJKLMN'),
  (5, null, 1, 'decode', 'ADGJMBEHKCFIL', 'ABCDEFGHIJKLM'),
  (5, null, 1, 'decode', 'AEIMBFJNCGKODHLP', 'ABCDEFGHIJKLMNOP'),
  (3, null, 3, 'decode', 'ABCJKLSTUDEFMNOVWGHIPQR', 'ABCDEFGHIJKLMNOPQRSTUVW'),
  (
    3,
    null,
    3,
    'decode',
    'ABCJKLSTUDEFMNOVWXGHIPQR',
    'ABCDEFGHIJKLMNOPQRSTUVWX',
  ),
  (
    3,
    null,
    3,
    'decode',
    'ABCJKLSTUDEFMNOVWXGHIPQRY',
    'ABCDEFGHIJKLMNOPQRSTUVWXY',
  ),
  (
    3,
    null,
    3,
    'decode',
    'ABCJKLSTUDEFMNOVWXGHIPQRYZa',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZa',
  ),
  (
    3,
    null,
    3,
    'decode',
    'ABCMNOYZaDEFPQRbGHISTUJKLVWX',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZab',
  ),
  (3, 4, 3, 'decode', 'ABCMNODEFPQRGHISTUJKLVW', 'ABCDEFGHIJKLMNOPQRSTUVW'),
  (3, 4, 3, 'decode', 'ABCMNODEFPQRGHISTUJKLVWX', 'ABCDEFGHIJKLMNOPQRSTUVWX'),
  (3, 4, 3, 'decode', 'ABCMNOYDEFPQRGHISTUJKLVWX', 'ABCDEFGHIJKLMNOPQRSTUVWXY'),
  (
    3,
    4,
    3,
    'decode',
    'ABCMNOYZaDEFPQRGHISTUJKLVWX',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZa',
  ),
  (
    3,
    4,
    3,
    'decode',
    'ABCMNOYZaDEFPQRbGHISTUJKLVWX',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZab',
  ),
  (0, 2, 1, 'decode', 'ACB', 'ABC'),
];

/// Tools, deren zweite Richtung die erste ist.
const _symmetric = {'kamasutra', 'porta', 'reverse'};

Future<String> _run(
  String tool,
  Map<String, Object?> values, [
  String mode = 'encode',
]) async {
  final output = await runOk(tool, {
    ...values,
    if (!_symmetric.contains(tool)) 'mode': mode,
  });
  return switch (output) {
    SectionsOutput(:final sections) =>
      (sections.first.output as TextOutput).value,
    _ => (output as TextOutput).value,
  };
}

void main() {
  for (final MapEntry(key: tool, value: cases) in _cases.entries) {
    for (final (settings, mode, input, expected) in cases) {
      test('$tool $mode $input $settings', () async {
        expect(await _run(tool, {...settings, 'input': input}, mode), expected);
      });
    }
  }

  for (final (rows, columns, width, mode, input, expected) in _transpositions) {
    test('Gitter $rows x $columns, $width, $mode, $input', () {
      final transpose = mode == 'encode'
          ? encryptTransposition
          : decryptTransposition;
      expect(
        transpose(input, rows: rows, columns: columns, width: width),
        expected,
      );
    });
  }

  test('Skytale schneidet nichts ab', () async {
    final values = {'input': 'ABCDEFG', 'rows': 3, 'columns': 1};
    expect(await _run('skytale', values), 'ADGBECF');
    expect(
      await _run('skytale', {...values, 'input': 'ADGBECF'}, 'decode'),
      'ABCDEFG',
    );
  });

  test('Porta mit 22 Buchstaben: ein Alphabet je Schlüsselpaar', () async {
    const pairs = 'AB CD EF GH IL MN OP QR ST VX YZ';
    final seen = <String>{};
    for (final pair in pairs.split(' ')) {
      final rows = {
        for (final key in pair.split(''))
          await _run('porta', {
            'input': 'ABCDEFGHILM',
            'key': key,
            'alphabet': '22',
          }),
      };
      expect(rows, hasLength(1), reason: pair);
      seen.addAll(rows);
    }
    expect(seen, hasLength(11));
    expect(seen.first, 'NOPQRSTVXYZ');
  });

  test('Porta: unbrauchbarer Schlüssel', () async {
    for (final key in ['', '12', 'JK']) {
      final error = await runErr('porta', {
        'input': 'ABC',
        'key': key,
        'alphabet': '22',
      });
      expect(error.code, 'error_porta_key');
    }
  });

  test('Ragbaby zeigt das Alphabet', () async {
    final output = await runOk('ragbaby', {'input': 'a', 'key': 'Jux 7x'});
    expect(
      ((output as SectionsOutput).sections.last.output as TextOutput).value,
      'UABCDEFGHIKLMNOPQRSTVWYZ',
    );
  });

  test('Jägerzaun behält Punkte und ordnet viele Latten', () async {
    const text = 'N 52.12.345 E 013.24.567';
    for (final key in [2, 3, 7, 40, 9999]) {
      final values = {'key': key, 'offset': 3};
      final cipher = await _run('railfence', {...values, 'input': text});
      expect(cipher, hasLength(text.length));
      expect(
        await _run('railfence', {...values, 'input': cipher}, 'decode'),
        text,
      );
    }
    // Mehr Latten als Zeichen, kein Passwort: Der Text bleibt.
    expect(await _run('railfence', {'input': text, 'key': 40}), text);
  });

  test('Rückwärts', () async {
    Future<String> run(String input, String order) =>
        _run('reverse', {'input': input, 'order': order});
    expect(await run('123 456 7890', 'all'), '0987 654 321');
    expect(await run('123 456\n7890', 'blocks'), '7890 456\n123');
    expect(await run(' 123  456', 'blocks'), '456  123 ');
    expect(await run('123 456\n7890', 'in_blocks'), '321 654\n0987');
    expect(await run('a😀b', 'all'), 'b😀a');
  });

  test('Echo', () async {
    const digits = '0123456789.';
    for (final (key, plain, cipher) in [
      ('1', '11', '11'),
      ('123AB', '131', '1BA'),
      (digits, '2125.125.48..5.9546.465.88', '203843384911.0481383984468'),
    ]) {
      expect(await _run('echo', {'input': plain, 'key': key}), cipher);
      expect(
        await _run('echo', {'input': cipher, 'key': key}, 'decode'),
        plain,
      );
    }
    for (final (input, key, code) in [
      ('1', '1', 'error_echo_short'),
      ('12', '12', 'error_echo_even'),
      ('12', '1', 'error_echo_character'),
      ('21', '1', 'error_echo_character'),
    ]) {
      for (final mode in ['encode', 'decode']) {
        final error = await runErr('echo', {
          'input': input,
          'key': key,
          'mode': mode,
        });
        expect(error.code, code);
      }
    }
  });

  test('Chao: Alphabet mit doppelten oder fehlenden Zeichen', () async {
    for (final alphabet in ['', 'ABC', 'A' * 26]) {
      final error = await runErr('chao', {
        'input': 'A',
        'plain_alphabet': 'custom',
        'plain_alphabet_custom': alphabet,
      });
      expect(error.code, 'error_chao_alphabet');
      expect(error.fields['field'], 'plain_alphabet_custom');
    }
  });
}
