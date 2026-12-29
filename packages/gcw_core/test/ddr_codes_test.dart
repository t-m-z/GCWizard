// Codetafeln der DDR. Die meisten Beispiele stammen aus den Tests der alten
// App.
import 'dart:math';

import 'package:gcw_core/domain/ddr_codes/titan_z.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _long = 'UEBSNVWOSTOK944UEBUNGSSPRUCH12DASWETTERUMSOROKA9442';
const _tapirLong =
    '72150 69374 76646 97064 61829 94444 81721 50735 76969 67472 53821 12281 '
    '54069 76170 71472 63696 44646 10829 94444 22838';

/// Tool, Klartext, Geheimtext; `null` als Klartext nach dem Entschlüsseln heißt:
/// derselbe Text ohne Leerzeichen und mit Füllpunkten.
const _both = <(String, String, String, String)>[
  ('tapir', 'ABE', '05183', 'ABE'),
  ('tapir', _long, _tapirLong, _long),
  ('zebra', 'abe', '04386', 'ABE'),
  ('zebra', 'WXYZ', '75767 77886', 'WXYZ'),
  ('zebra', 'schzeungder', '65797 34886', 'SCHZEUNGDER'),
  ('zebra', '1BE', '89111 89438', '1BE'),
  ('zebra', 'Straße', '67620 64668', 'STRASSE'),
  ('juno', 'aeinrs', '01234 59090', 'AEINRS..'),
  ('juno', 'nord 453', '38147 38944 45553 33899 09090', 'NORD453...'),
  ('juno', 'nachricht negativ', '65966 61390', 'NACHRICHTNEGATIV.'),
  ('juno', '5 Treff', '89555 89678 59090', '5TREFF..'),
  ('juno', 'A:', '08993', 'A:'),
  ('juno', 'Maßnahme', '65329 09090', 'MAßNAHME...'),
  (
    'jupiter',
    'BITTE VORSICHT BEI ORIGINAL Material. KEINE ORIGINALE SCHICKEN. '
        'NUR INHALT.',
    '71286 86195 81452 72768 67112 81427 52307 96541 90781 23181 42752 30791 '
        '57276 27278 13903 87423 76079 86909 09090',
    'BITTEVORSICHTBEIORIGINALMATERIAL.KEINEORIGINALESCHICKEN.NURINHALT....',
  ),
  ('code_535', 'aeinrs', '01234 58787', 'AEINRS..'),
  ('code_535', 'Nachricht negativ', '95969 61387', 'NACHRICHTNEGATIV.'),
  ('code_535', 'A(B)C', '08460 84618 78787', 'A(B)C...'),
  ('hva', 'rinste', '10265 83838', 'RINSTE..'),
  (
    'hva',
    'bericht bestätigen treff nord 456 ost',
    '92453 62491 98354 44555 66635 49653 83838',
    'BERICHTBESTÄTIGENTREFFNORD456OST...',
  ),
  ('hva', 'Post erhalten', '73383 83838', 'POST ERHALTEN....'),
];

const _decodeOnly = <(String, String, String)>[
  ('tapir', '510', 'BEA'),
  (
    'tapir',
    '38244 33832 25589 11665 58081 18200 22448 33377 89999 966',
    'N43 25.165\nE024 37.996',
  ),
  ('tapir', '85838', 'DDR'),
  ('tapir', '0860', 'ABRDA'),
  ('juno', '6785', 'TREFF'),
  ('juno', '0930', 'A:A'),
  ('juno', '89123', '□'),
  ('juno', '7', '□'),
  (
    'jupiter',
    '74230 79711 28911 12223 33898 73738 94445 55666 89728 17318 '
        '97778 88999',
    'FINALBEI123UND456CODE789',
  ),
  ('hva', '3512', '□'),
  ('hva', '8', 'E'),
];

Future<String> _run(
  String tool,
  String mode,
  String input, {
  String key = '',
  String? table,
}) async {
  final output = await runOk(tool, {
    'mode': mode,
    'input': input,
    'key': key,
    'table': ?table,
  });
  return (output as TextOutput).value;
}

void main() {
  for (final (tool, plain, cipher, back) in _both) {
    test('$tool $plain', () async {
      expect(await _run(tool, 'encode', plain), cipher);
      expect(await _run(tool, 'decode', cipher), back);
    });
  }

  for (final (tool, cipher, plain) in _decodeOnly) {
    test('$tool decode $cipher', () async {
      expect(await _run(tool, 'decode', cipher), plain);
    });
  }

  test('HV A 1970–1990', () async {
    const cipher = '14135 17966 66401 17643 84445 55666 38017 53232';
    expect(
      await _run(
        'hva',
        'encode',
        'bericht bestätigen treff nord 456 ost',
        table: '1970',
      ),
      cipher,
    );
    expect(
      await _run('hva', 'decode', cipher, table: '1970'),
      'BERICHTBESTÄTIGENTREFFNORD456OST..',
    );
    expect(await _run('hva', 'encode', '1-A', table: '1970'), '38111 38348');
  });

  test('Einmalschlüssel: modulo 10, der Rest bleibt', () async {
    const cipher =
        '84495 26164 76646 97064 61829 94444 81721 50735 76969 67472 53821 '
        '12281 54069 76170 71472 63696 44646 10829 94444 22838';
    for (final key in ['123456789', '12345 abc 678 9']) {
      expect(await _run('tapir', 'encode', _long, key: key), cipher);
      expect(await _run('tapir', 'decode', cipher, key: key), _long);
    }
  });

  test('Ausdrücke aus mehreren Wörtern brauchen eine Wortgrenze', () async {
    expect(await _run('juno', 'encode', 'Reaktion auf'), '67039 09090');
    expect(
      await _run(
        'juno',
        'decode',
        await _run('juno', 'encode', 'Reaktion Aufträge'),
      ),
      startsWith('REAKTION (AUF)AUFTR'),
    );
  });

  test('Codebuch: 100 Einträge, jedes Wort hat einen', () {
    expect(titanZWords, hasLength(100));
    expect(titanZWords.keys, containsAll(titanZCodes.values.toSet()));
  });

  test('Beliebige Ziffern lassen sich lesen', () async {
    final random = Random(1);
    for (final tool in _both.map((c) => c.$1).toSet()) {
      for (var i = 0; i < 300; i++) {
        await _run(
          tool,
          'decode',
          [for (var j = 0; j <= random.nextInt(20); j++) random.nextInt(10)]
              .join(),
        );
      }
    }
  });

  test('535 kennt keine Ziffern', () async {
    final error = await runErr('code_535', {
      'mode': 'encode',
      'input': 'Nord 4',
      'key': '',
    });
    expect(error.code, 'error_code_535_digits');
  });
}
