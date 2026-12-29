// Hill, Homophon, Primzahl-Alphabet, Mexican-Army-Scheibe und Solitaire. Die
// Tabelle stammt aus den Tests der alten App.
import 'dart:math';

import 'package:gcw_core/domain/primes/primes.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/hill/matrix.dart';
import 'package:gcw_core/tools/crypto/homophone/frequencies.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Tool → Einstellungen, Richtung, Eingabe, Ergebnis.
const _cases = <String, List<(Map<String, Object>, String, String, String)>>{
  'hill': [
    (
      {'key': 'hill', 'size': 2, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'encode',
      '!',
      '!',
    ),
    (
      {'key': 'hill', 'size': 2, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'encode',
      'short example',
      'APADJ TFTWLFJ',
    ),
    (
      {'key': 'hill', 'size': 2, 'alphabet': 'abcdefghijklmnopqrstuvwxyz'},
      'encode',
      'short example',
      'APADJ TFTWLFJ',
    ),
    (
      {'key': 'GYBNQKURP', 'size': 3, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'encode',
      'ACT',
      'POH',
    ),
    (
      {
        'key': 'GYBNQKURP',
        'size': 3,
        'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
        'fill': '',
      },
      'encode',
      'ACT',
      'POH',
    ),
    (
      {'key': 'BACK UP', 'size': 3, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'encode',
      'retreat now',
      'DPQRQEV KPQLR',
    ),
    (
      {
        'key': 'UCBVQLZUOSHMZWXE',
        'size': 4,
        'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
      },
      'encode',
      'TREFFE KONTAKTPERSON UM DREI UHR IM STADTPARK',
      'DPKZWE QFOTUDRZODPXD TJ CZTS FXL DY GSCCDRHNCU',
    ),
    (
      {
        'key': 'UCBVQLZUOSHMZWXE',
        'size': 4,
        'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789',
      },
      'encode',
      'TREFFE KONTAKTPERSON UM DREI UHR IM STADTPARK',
      'THMZQG U5EF61PJM33PH VX K3RY 9FF ZK 8SQQHXX7EM',
    ),
    (
      {'key': 'BACK UP', 'size': 3, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'encode',
      'retreat now!',
      'DPQRQEV KPQ!LR',
    ),
    (
      {'key': 'hill', 'size': 2, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'decode',
      '!',
      '!',
    ),
    (
      {'key': 'hill', 'size': 2, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'decode',
      'APADJ TFTWLFJ',
      'SHORT EXAMPLE',
    ),
    (
      {'key': 'hill', 'size': 2, 'alphabet': 'abcdefghijklmnopqrstuvwxyz'},
      'decode',
      'APADJ TFTWLFJ',
      'SHORT EXAMPLE',
    ),
    (
      {'key': 'GYBNQKURP', 'size': 3, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'decode',
      'POH',
      'ACT',
    ),
    (
      {
        'key': 'GYBNQKURP',
        'size': 3,
        'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
        'fill': '',
      },
      'decode',
      'POH',
      'ACT',
    ),
    (
      {'key': 'alphabet', 'size': 3, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'decode',
      'SYICHOLER',
      'WEARESAFE',
    ),
    (
      {'key': 'BACK UP', 'size': 3, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'decode',
      'DPQRQEV KPQLR',
      'RETREAT NOWXX',
    ),
    (
      {
        'key': 'UCBVQLZUOSHMZWXE',
        'size': 4,
        'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
      },
      'decode',
      'DPKZWE QFOTUDRZODPXD TJ CZTS FXL DY GSCCDRHNCU',
      'TREFFE KONTAKTPERSON UM DREI UHR IM STADTPARKX',
    ),
    (
      {
        'key': 'UCBVQLZUOSHMZWXE',
        'size': 4,
        'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789',
      },
      'decode',
      'THMZQG U5EF61PJM33PH VX K3RY 9FF ZK 8SQQHXX7EM',
      'TREFFE KONTAKTPERSON UM DREI UHR IM STADTPARKX',
    ),
    (
      {'key': 'BACK UP', 'size': 3, 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'},
      'decode',
      'DPQRQEV KPQ!LR',
      'RETREAT NOW!XX',
    ),
  ],
  'solitaire': [
    ({'key': ''}, 'encode', 'DONOTUSEPC', 'HLXMB TKKTJ'),
    ({'key': ''}, 'encode', 'AAAAAAAAAA', 'EXKYI ZSGEH'),
    ({'key': 'FOO'}, 'encode', 'AAAAAAAAAAAAAAA', 'ITHZU JIWGR FARMW'),
    ({'key': 'FOO'}, 'encode', 'AAAA AAAAAA AAAAA', 'ITHZU JIWGR FARMW'),
    ({'key': 'FOO'}, 'encode', 'AAAAAAAAAAAAAAAX', 'ITHZU JIWGR FARMW BQTSP'),
    ({'key': 'CRYPTONOMICON'}, 'encode', '*SOLITAIRE', 'KIRAK SFJAN'),
    ({'key': 'CRYPTONOMICON'}, 'encode', '*SOLITAIRE1234567', 'KIRAK SFJAN'),
    ({'key': 'CRYPTONOMICON'}, 'encode', '*solitaire1234567', 'KIRAK SFJAN'),
    ({'key': 'CRYPTONOMICON'}, 'encode', '*SOLItaire1234567', 'KIRAK SFJAN'),
    (
      {'key': 'CRYPTONOMICON'},
      'encode',
      '*SOLItaire1234567 *%&/',
      'KIRAK SFJAN',
    ),
    ({'key': ''}, 'encode', '*%&/', ''),
    ({'key': ''}, 'encode', 'ABC*%&/', 'EYMVF'),
    ({'key': ''}, 'decode', 'HLXMB TKKTJ', 'DONOTUSEPC'),
    ({'key': ''}, 'decode', 'EXKYI ZSGEH', 'AAAAAAAAAA'),
    ({'key': 'FOO'}, 'decode', 'ITHZU JIWGR FARMW', 'AAAAAAAAAAAAAAA'),
    ({'key': 'FOO'}, 'decode', 'ITHZUJIWGRFARMW', 'AAAAAAAAAAAAAAA'),
    (
      {'key': 'FOO'},
      'decode',
      'ITHZU JIWGR FARMW BQTSP',
      'AAAAAAAAAAAAAAAXXXXX',
    ),
    ({'key': 'CRYPTONOMICON'}, 'decode', 'KIRAK SFJAN1234567', 'SOLITAIREX'),
    ({'key': 'CRYPTONOMICON'}, 'decode', 'KIRak SFJAN123456', 'SOLITAIREX'),
    (
      {'key': 'CRYPTONOMICON'},
      'decode',
      'KIRak SFJAN12345671234567 *%&/',
      'SOLITAIREX',
    ),
    ({'key': ''}, 'decode', '*%&/', ''),
    ({'key': ''}, 'decode', 'EYMVF', 'ABCXX'),
  ],
  'mexicanarmycipherwheel': [
    (
      {'ring1': 22, 'ring2': 40, 'ring3': 58, 'ring4': 90},
      'decode',
      '406304088055',
      'AFIMQX',
    ),
    (
      {'ring1': 22, 'ring2': 40, 'ring3': 58, 'ring4': 90},
      'decode',
      '900104521287',
      'AFIMQX',
    ),
    (
      {'ring1': 22, 'ring2': 40, 'ring3': 58, 'ring4': 90},
      'decode',
      '229598703019',
      'AFIMQX',
    ),
    (
      {'ring1': 26, 'ring2': 30, 'ring3': 78, 'ring4': 102},
      'decode',
      '780584424699',
      'AFIMQX',
    ),
    (
      {'ring1': 26, 'ring2': 30, 'ring3': 78, 'ring4': 102},
      'decode',
      '268138886827',
      'AFIMQX',
    ),
    (
      {'ring1': 7, 'ring2': 34, 'ring3': 74, 'ring4': 95},
      'decode',
      '340056195004',
      'AFIMQX',
    ),
    (
      {'ring1': 7, 'ring2': 34, 'ring3': 74, 'ring4': 95},
      'decode',
      '951242602392',
      'AFIMQX',
    ),
  ],
  'homophone': [
    (
      {'alphabet': 'de', 'rotation': 1, 'multiplier': 3},
      'decode',
      '58 48 37 58 999',
      'TEST',
    ),
    (
      {'alphabet': 'en', 'rotation': 3, 'multiplier': 7},
      'decode',
      '88,40\n46 88',
      'TEST',
    ),
    (
      {'alphabet': 'ru', 'rotation': 1, 'multiplier': 9},
      'decode',
      '42 04 41 02 21 04 69 55 41 09 91',
      'КОНТРОЛЬНАЯ',
    ),
    (
      {'key_type': 'map', 'key': 'a = 7 107; b: 9\n1=3'},
      'decode',
      '7 9 107 3',
      'ABA1',
    ),
  ],
  'primealphabet': [
    ({}, 'decode', '2 3 5 89 97 101', 'ABCXYZ'),
    ({}, 'decode', '2 103 241', 'AAA'),
    ({}, 'decode', '0 1 2 003 4', '□□AB□'),
    ({'first': 4}, 'decode', '3 5 89 97 101', '□AVWX'),
    ({'first': 103}, 'decode', '103 239 839 677 887', 'AZPSX'),
    ({}, 'encode', 'Abc, xyz', '2 3 5 89 97 101'),
    ({'first': 240, 'last': 398}, 'encode', 'ABYZ', '241 251 389 397'),
  ],
};

Future<List<String>> _run(
  String tool,
  Map<String, Object?> values, [
  String mode = 'encode',
  int seed = 1,
]) async => switch (await runOk(tool, {
  ...values,
  'mode': mode,
  if (mode == 'encode' && !{'hill', 'solitaire'}.contains(tool)) 'seed': seed,
})) {
  SectionsOutput(:final sections) => [
    for (final section in sections) (section.output as TextOutput).value,
  ],
  final output => [(output as TextOutput).value],
};

void main() {
  for (final MapEntry(key: tool, value: cases) in _cases.entries) {
    for (final (settings, mode, input, expected) in cases) {
      test('$tool $mode $input $settings', () async {
        final output = await _run(tool, {...settings, 'input': input}, mode);
        expect(output.first, expected);
      });
    }
  }

  test('Umkehrmatrix mal Matrix ist die Einheitsmatrix', () {
    final random = Random(1);
    for (final modulus in [2, 26, 29, 36, 100]) {
      for (var size = 2; size <= 10; size++) {
        for (var i = 0; i < 20; i++) {
          final matrix = [
            for (var r = 0; r < size; r++)
              [for (var c = 0; c < size; c++) random.nextInt(modulus)],
          ];
          final inverse = invertMatrix(matrix, modulus);
          if (inverse == null) continue;
          for (var r = 0; r < size; r++) {
            for (var c = 0; c < size; c++) {
              var sum = 0;
              for (var k = 0; k < size; k++) {
                sum += matrix[r][k] * inverse[k][c];
              }
              expect(sum % modulus, r == c ? 1 : 0);
            }
          }
        }
      }
    }
    expect(
      invertMatrix([
        [2, 4],
        [6, 8],
      ], 26),
      isNull,
    );
  });

  test('Hill: Alphabet mit Umlauten, Satzende bleibt', () async {
    final values = {'key': 'HILL', 'alphabet': 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ'};
    final [cipher, matrix, _] = await _run('hill', {
      ...values,
      'input': 'Für das Finale 52!',
    });
    expect(matrix, ' 7  8\n11 11');
    expect(cipher, endsWith(' 52!'));
    expect(
      (await _run('hill', {...values, 'input': cipher}, 'decode')).first,
      'FÜR DAS FINALE 52!',
    );
  });

  test('Hill: nicht umkehrbarer Schlüssel', () async {
    const values = {'key': 'HILLMAGIC', 'size': 3};
    final output = await runOk('hill', {
      ...values,
      'mode': 'encode',
      'input': 'GFG',
    });
    final first = (output as SectionsOutput).sections.first;
    expect(first.labelKey, 'hill.text_one_way');
    expect((first.output as TextOutput).value, 'SWK');
  });

  test('Homophon: je Prozent eine Zahl', () {
    for (final MapEntry(:key, :value) in letterFrequencies.entries) {
      expect(value.values.reduce((a, b) => a + b), 100, reason: key);
    }
  });

  test('Verschlüsseln mit Zufall lässt sich entschlüsseln', () async {
    for (final (tool, settings) in [
      ('homophone', {'rotation': 5, 'multiplier': 7}),
      ('homophone', {'key_type': 'map', 'key': 'T=1 2 3\nE=4 5 6\nS=7 8'}),
      ('primealphabet', {'first': 7, 'last': 2000}),
      ('mexicanarmycipherwheel', {'ring1': 5, 'ring3': 78, 'ring4': 101}),
    ]) {
      final ciphers = <String>{};
      for (var seed = 1; seed <= 20; seed++) {
        final values = {...settings, 'input': 'Testtestset'};
        final cipher = (await _run(tool, values, 'encode', seed)).first;
        expect((await _run(tool, values, 'encode', seed)).first, cipher);
        ciphers.add(cipher);
        expect(
          (await _run(
            tool,
            {...settings, 'input': cipher}..remove('last'),
            'decode',
          )).first,
          'TESTTESTSET',
        );
      }
      expect(ciphers.length, greaterThan(5), reason: tool);
    }
  });

  test('Scheibe: vier leere Felder, 100 heißt 00', () async {
    final table = (await _run('mexicanarmycipherwheel', {
      'input': 'A',
      'ring4': 100,
    })).last;
    expect(table, startsWith('A = 01 27 53 00\nB = 02 28 54\n'));
    expect(table, endsWith('Z = 26 52 78 99'));
  });

  test('Primzahlen', () {
    expect(primesUpTo(1), isEmpty);
    expect(primesUpTo(30), [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]);
    expect(primesUpTo(1000000), hasLength(78498));
  });

  test('Fehler', () async {
    final hundred = List.generate(100, (i) => i).join(' ');
    for (final (tool, mode, values, code) in [
      ('hill', 'encode', {'key': '!'}, 'error_hill_key_empty'),
      ('hill', 'encode', {'key': 'A', 'alphabet': 'AA'}, 'error_hill_alphabet'),
      ('hill', 'encode', {'key': 'HILL', 'fill': 'XY'}, 'error_hill_fill'),
      ('hill', 'decode', {'key': 'AA'}, 'error_hill_key'),
      ('homophone', 'decode', {'multiplier': 15}, 'error_homophone_multiplier'),
      (
        'homophone',
        'decode',
        {'key_type': 'list', 'key': '1 2'},
        'error_homophone_count',
      ),
      (
        'homophone',
        'decode',
        {'key_type': 'list', 'key': hundred.replaceFirst('0', '1')},
        'error_homophone_duplicate',
      ),
      (
        'homophone',
        'decode',
        {'key_type': 'map', 'key': 'A = 1\nB'},
        'error_homophone_table',
      ),
      (
        'primealphabet',
        'encode',
        {'input': 'Z', 'last': 97},
        'error_primealphabet_letter',
      ),
      (
        'primealphabet',
        'decode',
        {'input': '99999999999999999999'},
        'error_primealphabet_limit',
      ),
    ]) {
      final error = await runErr(tool, {
        'input': 'ABC',
        'mode': mode,
        if (mode == 'encode' && tool != 'hill') 'seed': 1,
        ...values,
      });
      expect(error.code, code);
    }
  });
}
