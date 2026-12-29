// Bacon, römische Zahlen, Spielsprachen, TomTom, Slash & Pipe, Decabit, RC4
// und Rabbit. Die meisten Werte stammen aus den Tests der alten App.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Texte aller Abschnitte des Ergebnisses.
Future<List<String>> _run(String tool, Map<String, Object> values) async =>
    switch (await runOk(tool, values)) {
      SectionsOutput(:final sections) => [
        for (final section in sections) (section.output as TextOutput).value,
      ],
      final output => [(output as TextOutput).value],
    };

/// Tool → Einstellungen, Text, Code. Geprüft in beide Richtungen.
final _pairs = <String, List<(Map<String, Object>, String, String)>>{
  'bacon': [
    ({}, 'KUHU', 'ABAABBAABBAABBBBAABB'),
    ({'alphabet': 'full'}, 'JVZ', 'ABAABBABABBBAAB'),
    ({'signs': '01'}, 'AZ', '0000010111'),
    ({'swapped': true}, 'AZ', 'BBBBBABAAA'),
    ({'signs': '01', 'swapped': true}, 'AZ', '1111101000'),
  ],
  'chickenlanguage': [
    ({}, 'hühner', 'hühüdefühnehedefer'),
    ({}, 'eier', 'eiheidefeiehedefer'),
    ({}, 'häuser ß', 'häuhäudefäusehedefer ß'),
  ],
  'spoonlanguage': [
    ({}, 'löffel', 'lölewöffelewel'),
    ({}, 'die bäume', 'dielewie bäulewäumelewe'),
  ],
  'robberlanguage': [({}, 'räuber', 'roräuboberor')],
  'piglatin': [
    ({}, 'Pig latin', 'Ig-pay atin-lay'),
    ({}, 'quiet question', 'iet-quay estion-quay'),
    ({}, 'apple', 'apple-ay'),
  ],
  'duckspeak': [
    ({}, 'A', 'Nak? Nanak'),
    ({}, 'ü\nz', 'naknaknak naknak Nak Naknaknaknak Naknaknak Naknaknaknak'),
    ({'version': 'digits'}, '042', 'Nak Nak? Nananak'),
  ],
  'judoon': [({}, 'doctor who 1', 'do plo co to plo ro sho wo ho plo sho ha')],
  'tomtom': [
    ({}, 'ABJZ', r'/ // \/ /\/\'),
    ({'slash': 'a', 'backslash': 'b'}, 'EK', 'ab bba'),
    ({'slash': r'\', 'backslash': '/'}, 'A', r'\'),
  ],
  'slash_and_pipe': [
    ({}, 'BJN', r'|\ |\\ |/|'),
    ({'slash': '0', 'backslash': '1', 'pipe': '3'}, 'ANZ', '3 303 3333'),
    ({'table': 'underland'}, 'BJEP', r'|\ |\\ \ \\'),
    ({'table': 'codeofclaw'}, 'CKEQ', r'|\ |\\ \ \\'),
  ],
  'decabit': [
    ({'numeric': true}, '0 1 5', '--+-+++-+- +--+++--+- ++--+++---'),
    ({'numeric': true, 'plus': '1', 'minus': '0'}, '1', '1001110010'),
  ],
  'romannumbers': [
    ({}, '1 4 1999 2026', 'I IV MCMXCIX MMXXVI'),
    ({}, '100000', 'M' * 100),
  ],
};

/// Schlüssel, Vektor, Anfang des Schlüsselstroms: Vergleichswerte des
/// Projekts eSTREAM.
const _rabbit = [
  (
    '00000000000000000000000000000000',
    '0000000000000000',
    'ED B7 05 67 37 5D CD 7C D8 95 54 F8 5E 27 A7 C6 '
        '8D 4A DC 70 32 29 8F 7B D4 EF F5 04 AC A6 29 5F',
  ),
  (
    '00000000000000000000000000000000',
    '597E26C175F573C3',
    '6D 7D 01 22 92 CC DC E0 E2 12 00 58 B9 4E CD 1F '
        '2E 6F 93 ED FF 99 24 7B 01 25 21 D1 10 4E 5F A7',
  ),
  (
    '00000000000000000000000000000000',
    '2717F4D21A56EBA6',
    '4D 10 51 A1 23 AF B6 70 BF 8D 85 05 C8 D8 5A 44 '
        '03 5B C3 AC C6 67 AE AE 5B 2C F4 47 79 F2 C8 96',
  ),
];

void main() {
  for (final MapEntry(key: tool, value: pairs) in _pairs.entries) {
    group(tool, () {
      for (final (settings, text, code) in pairs) {
        test('$settings $text', () async {
          final encoded = await _run(tool, {
            'mode': 'encode',
            ...settings,
            'input': text,
          });
          expect(encoded.first, code);
          final decoded = await _run(tool, {
            'mode': 'decode',
            ...settings,
            'input': code,
          });
          expect(decoded.first, text);
        });
      }
    });
  }

  test('Jeder Buchstabe hat einen eigenen Code', () async {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (final (tool, settings) in [
      ('tomtom', <String, Object>{}),
      for (final table in ['common', 'underland', 'codeofclaw'])
        ('slash_and_pipe', {'table': table}),
    ]) {
      final code = await _run(tool, {
        'mode': 'encode',
        ...settings,
        'input': letters,
      });
      final text = await _run(tool, {
        'mode': 'decode',
        ...settings,
        'input': code.first,
      });
      expect(text.first, letters, reason: '$tool $settings');
    }
  });

  test('Unbekannte Gruppen werden □', () async {
    for (final (tool, input, expected) in [
      ('bacon', 'BBBBBAAAAA', '□A'),
      ('duckspeak', 'Nak? quak Nak? Nanak', '□A'),
      ('judoon', 'blo  xyz bo', 'a□b'),
      ('tomtom', r'/ //////// //', 'A□B'),
      ('slash_and_pipe', r'| \|\|\| ||', 'A□C'),
    ]) {
      expect(await _run(tool, {'mode': 'decode', 'input': input}), [
        expected,
      ], reason: tool);
    }
  });

  test('Römische Zahlen: beide Schreibweisen, fremde Zeichen', () async {
    expect(await _run('romannumbers', {'mode': 'encode', 'input': '4\n49'}), [
      'IV XLIX',
      'IIII XXXXVIIII',
    ]);
    expect(
      await _run('romannumbers', {'mode': 'decode', 'input': 'xiv, – C'}),
      ['14 100', '16 100'],
    );
  });

  test('Bacon-Chiffre untersuchen', () async {
    // Schon ein Code, auch mit Leerzeichen und als 0 und 1.
    for (final code in ['AAAAB BAAAA', '00001 10000']) {
      expect(await _run('bacon_analyze', {'input': code}), ['BR']);
    }
    // Groß ist A, klein ist B; A bis M ist A, N bis Z ist B.
    expect(await _run('bacon_analyze', {'input': 'Am Berg CDE Nun ost'}), [
      'B', 'AAAAB', // Wortanfänge, Schreibung
      'D', 'AAABB', // Wortanfänge, Alphabet
      'MR□', 'ABABBBAAAABBBBB',
      'BB□', 'AAAABAAAABBBBBB',
    ]);
  });

  test('Decabit überspringt, was kein Code ist', () async {
    expect(
      await _run('decabit', {
        'mode': 'decode',
        'numeric': true,
        'input': '+ --+-+++-+- x ++--+++---',
      }),
      ['0 5'],
    );
  });

  test('RC4 rechnet wie die alte App', () async {
    Future<List<String>> rc4(
      String input,
      String key,
      String format, [
      String inputFormat = 'auto',
    ]) => _run('rc4', {
      'input': input,
      'input_format': inputFormat,
      'key': key,
      'output_format': format,
    });
    expect(await rc4('ABCDEF', 'FEDCBA', 'hex'), ['35 6A 3E']);
    expect(await rc4('ABCDEF', 'FE', 'text'), ['.Úð']);
    for (final input in [
      '01000001 01000010 01000011 01000100 01000101 01000110',
      '010000010100001001000011010001000100010101000110',
    ]) {
      expect(await rc4(input, '11111110', 'hex'), ['72 55 5C DD 7D 1E']);
    }
    // Bekannter Vergleichswert: Schlüssel „Key“, Text „Plaintext“.
    expect(await rc4('Plaintext', 'Key', 'hex'), [
      'BB F3 16 E8 D9 40 AF 0A D3',
    ]);
    expect(await rc4('80 108', 'Key', 'decimal', 'decimal'), ['187 243']);
  });

  test('Rabbit erzeugt die Schlüsselströme von eSTREAM', () async {
    for (final (key, iv, stream) in _rabbit) {
      expect(
        await _run('rabbit', {
          'input': '00' * 32,
          'input_format': 'hex',
          'key': key,
          'key_format': 'hex',
          'iv': iv,
          'iv_format': 'hex',
          'output_format': 'hex',
        }),
        [stream],
      );
    }
  });

  test('Rabbit ohne Vektor rechnet mit acht Nullen', () async {
    final values = {'input': 'Test', 'key': 'Test', 'output_format': 'hex'};
    expect(
      await _run('rabbit', values),
      await _run('rabbit', {...values, 'iv': '00', 'iv_format': 'hex'}),
    );
  });

  test('Fehler nennen Feld und Grund', () async {
    for (final (tool, values, code, field) in [
      ('romannumbers', {'mode': 'encode', 'input': '0'}, _roman, 'input'),
      ('romannumbers', {'mode': 'encode', 'input': 'x'}, _roman, 'input'),
      ('romannumbers', {'mode': 'encode', 'input': '100001'}, _roman, 'input'),
      (
        'duckspeak',
        {'mode': 'encode', 'input': 'a€'},
        'error_duckspeak_char',
        'input',
      ),
      (
        'tomtom',
        {'mode': 'encode', 'input': 'a', 'slash': r'\'},
        'error_stroke_signs',
        'slash',
      ),
      (
        'decabit',
        {'mode': 'encode', 'input': '1', 'plus': '-'},
        'error_decabit_signs',
        'plus',
      ),
      (
        'decabit',
        {'mode': 'encode', 'input': '127', 'numeric': true},
        'error_decabit_number',
        'input',
      ),
      ('rc4', {'input': 'a', 'key': ''}, 'error_byte_cipher_no_key', 'key'),
      ('rc4', {'input': '€', 'key': 'a'}, 'error_byte_cipher_text', 'input'),
      (
        'rabbit',
        {'input': 'a', 'key': 'a', 'iv': '256', 'iv_format': 'decimal'},
        'error_byte_cipher_format',
        'iv',
      ),
    ]) {
      final error = await runErr(tool, values);
      expect(error.code, code, reason: '$tool $values');
      expect(error.fields['field'], field, reason: '$tool $values');
    }
  });
}

const _roman = 'error_romannumbers_number';
