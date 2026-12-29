// Verwandte von Vigenère: Gronsfeld, Trithemius, One-Time-Pad, Larrabee und die
// Rotationen mit wählbarem Schlüssel. Die Tabellen stammen aus den Tests der
// alten App.
import 'package:gcw_core/domain/alphabets/letters.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/larrabee/digits.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Tool → Einstellungen, Richtung, Eingabe, Ergebnis.
const _cases = <String, List<(Map<String, Object>, String, String, String)>>{
  'gronsfeld': [
    (
      {'key': '', 'variant': 'repeat', 'first_value': 0},
      'encode',
      'ABC',
      'ABC',
    ),
    (
      {'key': '012', 'variant': 'repeat', 'first_value': 0},
      'encode',
      'ABC',
      'ACE',
    ),
    (
      {'key': '567', 'variant': 'repeat', 'first_value': 0},
      'encode',
      'ABC',
      'FHJ',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 0},
      'encode',
      'ABCDEF',
      'ACCEEG',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 0},
      'encode',
      'ABCDEF',
      'ACCEGI',
    ),
    (
      {'key': '012', 'variant': 'repeat', 'first_value': 0},
      'encode',
      'Abc',
      'Ace',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 0},
      'encode',
      'AbCDeF',
      'AcCEeG',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 0},
      'encode',
      'ABcdeF',
      'ACcegI',
    ),
    (
      {'key': '012', 'variant': 'repeat', 'first_value': 0},
      'encode',
      'Ab12c',
      'Ac12e',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 0},
      'encode',
      ' A%67bC DeF_',
      ' A%67cC EeG_',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 0},
      'encode',
      'A Bcd23eF',
      'A Cce23gI',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 1},
      'encode',
      'AbCDeF',
      'BdDFfH',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 13},
      'encode',
      'AbCDeF',
      'NpPRrT',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 26},
      'encode',
      'AbCDeF',
      'AcCEeG',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 27},
      'encode',
      'AbCDeF',
      'BdDFfH',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 52},
      'encode',
      'AbCDeF',
      'AcCEeG',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -1},
      'encode',
      'AbCDeF',
      'ZbBDdF',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -13},
      'encode',
      'AbCDeF',
      'NpPRrT',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -26},
      'encode',
      'AbCDeF',
      'AcCEeG',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -27},
      'encode',
      'AbCDeF',
      'ZbBDdF',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -52},
      'encode',
      'AbCDeF',
      'AcCEeG',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 1},
      'encode',
      'AbCDeF',
      'BdDFhJ',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 13},
      'encode',
      'AbCDeF',
      'NpPRtV',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 26},
      'encode',
      'AbCDeF',
      'AcCEgI',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 27},
      'encode',
      'AbCDeF',
      'BdDFhJ',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 52},
      'encode',
      'AbCDeF',
      'AcCEgI',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -1},
      'encode',
      'AbCDeF',
      'ZbBDfH',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -13},
      'encode',
      'AbCDeF',
      'NpPRtV',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -26},
      'encode',
      'AbCDeF',
      'AcCEgI',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -27},
      'encode',
      'AbCDeF',
      'ZbBDfH',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -52},
      'encode',
      'AbCDeF',
      'AcCEgI',
    ),
    (
      {'key': '', 'variant': 'repeat', 'first_value': 0},
      'decode',
      'ABC',
      'ABC',
    ),
    (
      {'key': '012', 'variant': 'repeat', 'first_value': 0},
      'decode',
      'ABC',
      'AAA',
    ),
    (
      {'key': '567', 'variant': 'repeat', 'first_value': 0},
      'decode',
      'ABC',
      'VVV',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 0},
      'decode',
      'ABCDEF',
      'AACCEE',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 0},
      'decode',
      'ABCDEF',
      'AACDCC',
    ),
    (
      {'key': '012', 'variant': 'repeat', 'first_value': 0},
      'decode',
      'Abc',
      'Aaa',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 0},
      'decode',
      'AbCDeF',
      'AaCCeE',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 0},
      'decode',
      'ABcdeF',
      'AAcdcC',
    ),
    (
      {'key': '012', 'variant': 'repeat', 'first_value': 0},
      'decode',
      'Ab12c',
      'Aa12a',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 0},
      'decode',
      ' A%67bC DeF_',
      ' A%67aC CeE_',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 0},
      'decode',
      'A Bcd23eF',
      'A Acd23cC',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 1},
      'decode',
      'AbCDeF',
      'ZzBBdD',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 13},
      'decode',
      'AbCDeF',
      'NnPPrR',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 26},
      'decode',
      'AbCDeF',
      'AaCCeE',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 27},
      'decode',
      'AbCDeF',
      'ZzBBdD',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': 52},
      'decode',
      'AbCDeF',
      'AaCCeE',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -1},
      'decode',
      'AbCDeF',
      'BbDDfF',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -13},
      'decode',
      'AbCDeF',
      'NnPPrR',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -26},
      'decode',
      'AbCDeF',
      'AaCCeE',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -27},
      'decode',
      'AbCDeF',
      'BbDDfF',
    ),
    (
      {'key': '01', 'variant': 'repeat', 'first_value': -52},
      'decode',
      'AbCDeF',
      'AaCCeE',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 1},
      'decode',
      'AbCDeF',
      'ZzCDbB',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 13},
      'decode',
      'AbCDeF',
      'NnCDpP',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 26},
      'decode',
      'AbCDeF',
      'AaCDcC',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 27},
      'decode',
      'AbCDeF',
      'ZzCDbB',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': 52},
      'decode',
      'AbCDeF',
      'AaCDcC',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -1},
      'decode',
      'AbCDeF',
      'BbCDdD',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -13},
      'decode',
      'AbCDeF',
      'NnCDpP',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -26},
      'decode',
      'AbCDeF',
      'AaCDcC',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -27},
      'decode',
      'AbCDeF',
      'BbCDdD',
    ),
    (
      {'key': '01', 'variant': 'autokey', 'first_value': -52},
      'decode',
      'AbCDeF',
      'AaCDcC',
    ),
  ],
  'trithemius': [
    ({'first_value': 0}, 'encode', 'ABC', 'ACE'),
    ({'first_value': 0}, 'encode', 'AAA', 'ABC'),
    ({'first_value': 0}, 'encode', 'ABCDEF', 'ACEGIK'),
    ({'first_value': 0}, 'encode', 'AAAAAA', 'ABCDEF'),
    ({'first_value': 0}, 'encode', 'Abc', 'Ace'),
    ({'first_value': 0}, 'encode', 'AbCDeF', 'AcEGiK'),
    ({'first_value': 0}, 'encode', 'ABcdeF', 'ACegiK'),
    ({'first_value': 0}, 'encode', 'Ab12c', 'Ac12e'),
    ({'first_value': 0}, 'encode', ' A%67bC DeF_', ' A%67cE GiK_'),
    ({'first_value': 0}, 'encode', 'A Bcd23eF', 'A Ceg23iK'),
    ({'first_value': 1}, 'encode', 'AbCDeF', 'BdFHjL'),
    ({'first_value': 13}, 'encode', 'AbCDeF', 'NpRTvX'),
    ({'first_value': 26}, 'encode', 'AbCDeF', 'AcEGiK'),
    ({'first_value': 27}, 'encode', 'AbCDeF', 'BdFHjL'),
    ({'first_value': 52}, 'encode', 'AbCDeF', 'AcEGiK'),
    ({'first_value': -1}, 'encode', 'AbCDeF', 'ZbDFhJ'),
    ({'first_value': -13}, 'encode', 'AbCDeF', 'NpRTvX'),
    ({'first_value': -26}, 'encode', 'AbCDeF', 'AcEGiK'),
    ({'first_value': -27}, 'encode', 'AbCDeF', 'ZbDFhJ'),
    ({'first_value': -52}, 'encode', 'AbCDeF', 'AcEGiK'),
    ({'first_value': 0}, 'decode', 'ABC', 'AAA'),
    ({'first_value': 0}, 'decode', 'AAA', 'AZY'),
    ({'first_value': 0}, 'decode', 'ABCDEF', 'AAAAAA'),
    ({'first_value': 0}, 'decode', 'AAAAAA', 'AZYXWV'),
    ({'first_value': 0}, 'decode', 'Abc', 'Aaa'),
    ({'first_value': 0}, 'decode', 'AbCDeF', 'AaAAaA'),
    ({'first_value': 0}, 'decode', 'ABcdeF', 'AAaaaA'),
    ({'first_value': 0}, 'decode', 'Ab12c', 'Aa12a'),
    ({'first_value': 0}, 'decode', ' A%67bC DeF_', ' A%67aA AaA_'),
    ({'first_value': 0}, 'decode', 'A Bcd23eF', 'A Aaa23aA'),
    ({'first_value': 1}, 'decode', 'AbCDeF', 'ZzZZzZ'),
    ({'first_value': 13}, 'decode', 'AbCDeF', 'NnNNnN'),
    ({'first_value': 26}, 'decode', 'AbCDeF', 'AaAAaA'),
    ({'first_value': 27}, 'decode', 'AbCDeF', 'ZzZZzZ'),
    ({'first_value': 52}, 'decode', 'AbCDeF', 'AaAAaA'),
    ({'first_value': -1}, 'decode', 'AbCDeF', 'BbBBbB'),
    ({'first_value': -13}, 'decode', 'AbCDeF', 'NnNNnN'),
    ({'first_value': -26}, 'decode', 'AbCDeF', 'AaAAaA'),
    ({'first_value': -27}, 'decode', 'AbCDeF', 'BbBBbB'),
    ({'first_value': -52}, 'decode', 'AbCDeF', 'AaAAaA'),
  ],
  'onetimepad': [
    ({'key': '', 'first_value': 1}, 'encode', 'ABC', 'ABC'),
    ({'key': 'A', 'first_value': 1}, 'encode', 'A', 'B'),
    ({'key': 'A', 'first_value': 0}, 'encode', 'A', 'A'),
    ({'key': 'A', 'first_value': 2}, 'encode', 'A', 'C'),
    ({'key': 'A', 'first_value': 27}, 'encode', 'A', 'B'),
    ({'key': 'B', 'first_value': 1}, 'encode', 'A', 'C'),
    ({'key': 'B', 'first_value': 0}, 'encode', 'A', 'B'),
    ({'key': 'B', 'first_value': 2}, 'encode', 'A', 'D'),
    ({'key': 'B', 'first_value': 27}, 'encode', 'A', 'C'),
    ({'key': 'abcdef', 'first_value': 1}, 'encode', 'AbcxyZ', 'BDFBDF'),
    ({'key': 'huijkl', 'first_value': 1}, 'encode', 'AbcxyZ', 'IWLHJL'),
    ({'key': 'abcdefgh', 'first_value': 1}, 'encode', 'AbcxyZ', 'BDFBDF'),
    ({'key': 'abc', 'first_value': 1}, 'encode', 'AbcxyZ', 'BDFXYZ'),
    ({'key': 'abcdef', 'first_value': 0}, 'encode', 'AbcxyZ', 'ACEACE'),
    ({'key': 'huijkl', 'first_value': 0}, 'encode', 'AbcxyZ', 'HVKGIK'),
    ({'key': 'abcdefgh', 'first_value': 2}, 'encode', 'AbcxyZ', 'CEGCEG'),
    ({'key': 'abc', 'first_value': 11}, 'encode', 'AbcxyZ', 'LNPXYZ'),
    ({'key': '1 2,3,,,4 5; 6', 'first_value': 1}, 'encode', 'AbcxyZ', 'BDFBDF'),
    ({'key': '', 'first_value': 1}, 'decode', 'ABC', 'ABC'),
    ({'key': 'A', 'first_value': 1}, 'decode', 'B', 'A'),
    ({'key': 'A', 'first_value': 0}, 'decode', 'A', 'A'),
    ({'key': 'A', 'first_value': 2}, 'decode', 'C', 'A'),
    ({'key': 'A', 'first_value': 27}, 'decode', 'B', 'A'),
    ({'key': 'B', 'first_value': 1}, 'decode', 'C', 'A'),
    ({'key': 'B', 'first_value': 0}, 'decode', 'B', 'A'),
    ({'key': 'B', 'first_value': 2}, 'decode', 'D', 'A'),
    ({'key': 'B', 'first_value': 27}, 'decode', 'C', 'A'),
    ({'key': 'abcdef', 'first_value': 1}, 'decode', 'bdfbdf', 'ABCXYZ'),
    ({'key': 'huijkl', 'first_value': 1}, 'decode', 'IWLHJL', 'ABCXYZ'),
    ({'key': 'abcdefgh', 'first_value': 1}, 'decode', 'BDFBDF', 'ABCXYZ'),
    ({'key': 'abc', 'first_value': 1}, 'decode', 'BDFXYZ', 'ABCXYZ'),
    ({'key': 'abcdef', 'first_value': 0}, 'decode', 'ACEACE', 'ABCXYZ'),
    ({'key': 'huijkl', 'first_value': 0}, 'decode', 'HVKGIK', 'ABCXYZ'),
    ({'key': 'abcdefgh', 'first_value': 2}, 'decode', 'CegceG', 'ABCXYZ'),
    ({'key': 'abc', 'first_value': 11}, 'decode', 'LNPXYZ', 'ABCXYZ'),
    ({'key': '1 2,3,,,4 5; 6', 'first_value': 1}, 'decode', 'bdfbdf', 'ABCXYZ'),
  ],
  'larrabee': [
    ({'key': ''}, 'encode', 'ABC', 'ABC'),
    ({'key': 'MNO'}, 'encode', 'ABC', 'MOQ'),
    ({'key': 'MN'}, 'encode', 'ABCDEF', 'MOOQQS'),
    ({'key': 'mnO'}, 'encode', 'Abc', 'Moq'),
    ({'key': 'MN'}, 'encode', 'AbCDeF', 'MoOQqS'),
    ({'key': 'mnO'}, 'encode', 'Ab12c', 'MoENNPo'),
    ({'key': 'MN'}, 'encode', ' A%67bC DeF_', ' M%DNSSoO QqS_'),
    ({'key': 'MN'}, 'encode', ' A123456789123', ' MDUNNPPRRTTVCPMOO'),
    (
      {'key': 'Jove'},
      'encode',
      'MOVE FORWARD IN FORCE',
      'VCQI OCMAJFY MW TJVLS',
    ),
    ({'key': 'Hope"'}, 'encode', 'SELL EVERYTHING', 'ZSAP LJTVFHWMUU'),
    ({'key': 'Hanover'}, 'encode', 'REMIT3750DOLLARS', 'YEZWOUUJGRXYSCSAEG'),
    ({'key': 'MNO'}, 'decode', 'MOQ', 'ABC'),
    ({'key': ''}, 'decode', 'ABC', 'ABC'),
    ({'key': 'MN'}, 'decode', 'MOOQQS', 'ABCDEF'),
    ({'key': 'mnO'}, 'decode', 'Moq', 'Abc'),
    ({'key': 'MN'}, 'decode', 'MoOQqS', 'AbCDeF'),
    ({'key': 'mnO'}, 'decode', 'MoENNPo', 'Ab12c'),
    ({'key': 'MN'}, 'decode', ' M%DNSSoO QqS_', ' A%67bC DeF_'),
    ({'key': 'MN'}, 'decode', ' M%dNSSoO QqS_', ' A%67bC DeF_'),
    ({'key': 'MN'}, 'decode', ' M%DnSSoO QqS_', ' A%67bC DeF_'),
    ({'key': 'MN'}, 'decode', ' M%DnsSoO QqS_', ' A%67bC DeF_'),
    ({'key': 'MN'}, 'decode', ' MDUNNPPRRTTVCPMOO', ' A123456789123'),
    ({'key': 'Decatur'}, 'decode', 'VERLBGD HHKAMYCB', 'SAPLIMM EDIATELY'),
    (
      {'key': 'Lodi'},
      'decode',
      'EVH XCSVQOSQB ZFGMCGLB',
      'THE PRESIDENT ORDERSIT',
    ),
    ({'key': 'Hero'}, 'decode', 'VRCMXHSSQN', 'ONLY2500'),
  ],
};

Future<String> _run(String tool, Map<String, Object?> values) async =>
    (await runOk(tool, values) as TextOutput).value;

Future<Map<String, String>> _sections(
  String tool,
  Map<String, Object?> values,
) async => {
  for (final section in (await runOk(tool, values) as SectionsOutput).sections)
    section.labelKey: (section.output as TextOutput).value,
};

void main() {
  for (final MapEntry(key: tool, value: cases) in _cases.entries) {
    for (final (settings, mode, input, expected) in cases) {
      test('$tool $mode $input $settings', () async {
        expect(
          await _run(tool, {...settings, 'mode': mode, 'input': input}),
          expected,
        );
      });
    }
  }

  test('Gronsfeld: Schlüssel ohne Ziffern', () async {
    final error = await runErr('gronsfeld', {'input': 'ABC', 'key': 'XY'});
    expect(error.code, 'error_gronsfeld_key');
    expect(await _run('gronsfeld', {'input': 'ABC', 'key': '1 2-3'}), 'BDF');
  });

  test('One-Time-Pad: Leerzeichen bleiben, Umlaute zählen nicht', () async {
    expect(
      await _run('onetimepad', {'input': 'ab cß', 'key': 'AB C'}),
      'BD Fẞ',
    );
  });

  test('Larrabee: Ziffern hin und zurück', () {
    expect(digitsToLetters('3750'), 'QDCGEJ');
    for (final text in ['0', '1234567890', '9' * 27, 'A1B22C333', '1.2']) {
      expect(lettersToDigits(digitsToLetters(text)), text);
    }
    // Drei Ziffern angekündigt, zwei da: kein Zahlblock.
    expect(lettersToDigits('QCAB'), 'QCAB');
  });

  test('ROT-123, ROT-XYZ, ROT-X', () async {
    expect(await _sections('rotation_rot123', {'input': 'Abc Z'}), {
      'letters.shifted': 'Bdf D',
      'letters.reverse': 'Zzz V',
    });
    for (final key in ['1,3,5', 'ACE']) {
      expect(await _sections('rotation_rotxyz', {'input': 'ABC', 'key': key}), {
        'letters.shifted': 'BEH',
        'letters.reverse': 'ZYX',
      });
    }
    expect(await _sections('rotation_general', {'input': 'Abc', 'key': 3}), {
      'letters.shifted': 'Def',
      'letters.reverse_key': '23',
      'letters.reverse': 'Xyz',
    });
    expect(
      await _sections('rotation_general', {
        'input': 'ab',
        'key': -4,
        'alphabet': 'custom',
        'custom_alphabet': 'abcde',
      }),
      {
        'letters.shifted': 'bc',
        'letters.reverse_key': '4',
        'letters.reverse': 'ea',
      },
    );
    final error = await runErr('rotation_general', {
      'input': 'A',
      'alphabet': 'custom',
    });
    expect(error.fields['field'], 'custom_alphabet');
  });

  test('Auswahl der Alphabete passt zu den Buchstaben', () {
    expect((lettersField.kind as ChoiceFieldKind).options.map((o) => o.id), [
      ...letterAlphabets.keys,
      'custom',
    ]);
  });
}
