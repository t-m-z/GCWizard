// Zielcode der Post. Die Beispiele stammen aus den Tests der alten App.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/postcode/logic/linear_code.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Striche, Postleitzahl, Prüfziffer, ob sie stimmt, Straße, Hausnummer,
/// Entgeltsicherung.
const _codes = [
  (' | ||||||  || | ||| || || | ||', '8502', '5', true, '', '', ''),
  (' 1 111111  11 1 111 11 11 1 11', '8502', '5', true, '', '', ''),
  (' I IIIIII  II I III II II I II', '8502', '5', true, '', '', ''),
  ('0I0IIIIII00II0I0III0II0II0I0II', '8502', '5', true, '', '', ''),
  ('_I_IIIIII__II_I_III_II_II_I_II', '8502', '5', true, '', '', ''),
  ('|   || || ||||  ||  |||||  ||||| | |', '31647', '9', true, '', '', ''),
  (
    '.||||||||.||||.||..||.|.||.|||||...||.||.||||..||..|||||..|||||.|.|||',
    '31647',
    '9',
    true,
    '876',
    '110',
    '',
  ),
  (
    '..||||||||.||||.||..||.|.||.|||||...||.||.||||..||..|||||..|||||.|.|||',
    '31647',
    '9',
    true,
    '876',
    '110',
    '',
  ),
  (
    '||||||||.||||.||..||.|.||.|||||...||.||.||||..||..|||||..|||||.|.|||',
    '31647',
    '9',
    true,
    '876',
    '110',
    '',
  ),
  (
    '||||||||.||||||||||||||||||..||.|.||||..|||||..|..|||||||..||...||||',
    '01065',
    '7',
    false,
    '300',
    '010',
    '',
  ),
  (
    '||||||||.||||||||||||||||||..||.|.||||..|||||..|..|||||||..|||...|||',
    '01065',
    '?',
    false,
    '300',
    '010',
    '',
  ),
  (
    '.|.||||.|.|||.|||||.|||||||||||||||||.|.|||.|.||||..|.|.|||.||.|||||..||.|.||||',
    '04209',
    '5',
    true,
    '500',
    '012',
    '54',
  ),
  (
    'l.ll..l.llllll.lllll.lllllll.l.lllllll.l.ll.l.llll..lllll..l..lllll...ll..llllll',
    '71065',
    '1',
    true,
    '505',
    '012',
    '83',
  ),
  (
    'l.ll.ll.llllll.lllll.lllllll.l.lllllll.l.ll.l.llll..lllll..l..lllll...ll..llllll',
    '71065',
    '1',
    true,
    '505',
    '012',
    '82',
  ),
  (
    '.||.||.||||||||||||.|||||||.|.|||||||.|.|||..||||..|||||..|..|||||||..||...||||',
    '01066',
    '7',
    true,
    '505',
    '010',
    '82',
  ),
  (
    '.||.||.||||||||||||.|||||||.|.|||||||.|.||.|.||||..|||||..|..|||||||..||.||.|||',
    '01065',
    '8',
    true,
    '505',
    '010',
    '82',
  ),
  (
    '..||.||.||||||||||||.|||||||.|.|||||||.|.||.|.||||..|||||..|..|||||||..||.||.|||',
    '01065',
    '8',
    true,
    '505',
    '010',
    '82',
  ),
  (
    '.|.|||||..|||||||||.|.||||||.|||||||||.|||.|.||||..|||||..|..|||||.|.|||..|||||',
    '51065',
    '3',
    true,
    '202',
    '810',
    '34',
  ),
  (
    '.|.|||||..|||||||||.|.||||||.|||||||||.||.|.|||.|.||||||..|..|||||.|.|||||..|||',
    '51022',
    '0',
    true,
    '202',
    '810',
    '34',
  ),
  (
    '|.|||||..|||||||||.|.||||||.|||||||||.||.|.|||.|.||||||..|..|||||.|.|||||..|||',
    '51022',
    '0',
    true,
    '202',
    '810',
    '34',
  ),
  (
    '|.|||||..|||||||||.|.||||||.|||||||||.||.|.|||.|.||||||..|..|||||.|.||||..||||',
    '51022',
    '6',
    false,
    '202',
    '810',
    '34',
  ),
  (
    '|.|.|||||..|||||||||.|.||||||.|||||||||.||.|.|||.|.||||||..|..|||||.|.||||...|||',
    '51022',
    '?',
    false,
    '202',
    '810',
    '34',
  ),
];

/// Länge, Postleitzahl, Straße, Hausnummer, Entgeltsicherung, Striche.
const _written = [
  (30, '8502', 0, 0, 0, '.|.||||||..||.|.|||.||.||.|.||'),
  (36, '90513', 0, 0, 0, '|..|||..|||||.|.|||||..|||.|.|.|.|||'),
  (
    69,
    '01066',
    505,
    10,
    0,
    '.||||||||.|||||||.|.|||||||.|.|||..||||..|||||..|..|||||||..||...||||',
  ),
  (
    80,
    '71065',
    505,
    12,
    54,
    '.|.||||.|.|||.|||||.|||||||.|.|||||||.|.||.|.||||..|||||..|..|||||...||..||||||',
  ),
  (
    80,
    '71065',
    505,
    12,
    83,
    '.||..|.||||||.|||||.|||||||.|.|||||||.|.||.|.||||..|||||..|..|||||...||..||||||',
  ),
  (
    80,
    '71065',
    505,
    12,
    82,
    '.||.||.||||||.|||||.|||||||.|.|||||||.|.||.|.||||..|||||..|..|||||...||..||||||',
  ),
];

Future<Map<String, String>> read(String code) async {
  final output = await runOk('postcode', {'code': code, 'mode': 'decode'});
  final table = (output as SectionsOutput).sections.first.output as TableOutput;
  return {
    for (final [key, value] in table.rows)
      key.replaceFirst('postcode.', ''): value,
  };
}

void main() {
  test('lesen', () async {
    for (final (code, postal, check, ok, street, house, fee) in _codes) {
      final result = await read(code);
      expect(result['postal'], postal, reason: code);
      expect(result['check'], check, reason: code);
      expect(result['check_result'] == 'postcode.check_ok', ok, reason: code);
      expect(result['street'] ?? '', street, reason: code);
      expect(result['house'] ?? '', house, reason: code);
      expect(result['fee'] ?? '', fee, reason: code);
    }
  });

  test('schreiben', () async {
    for (final (length, postal, street, house, fee, bars) in _written) {
      final output = await runOk('postcode', {
        'mode': 'encode',
        'length': 'l$length',
        'postal': postal,
        'street': street,
        'house': house,
        'fee': fee,
      });
      expect((output as TextOutput).value, bars);
      expect((await read(bars))['postal'], postal);
    }
  });

  test('unlesbare Ziffern stehen als Fragezeichen da', () async {
    // Die alte App brach hier ab.
    final result = await read('1' * 36);
    expect(result['postal'], '?????');
    expect(result['check_result'], 'postcode.check_unknown');
    final (code, _) = decodePostcode('|   || || ||||  ||  |||||  ||||| | |');
    expect(code!.digits.first, (
      part: PostcodePart.postal,
      bars: '|...|',
      digit: '7',
    ));
    // Eine Ziffer gestört.
    expect(
      (await read('|||||| || ||||  ||  |||||  ||||| | |'))['postal'],
      '3164?',
    );
  });

  test('Fehler', () async {
    for (final (code, error) in [
      (
        'l.ll....lll.llll.lll.lllll.llllllllllll...l..lll..lllll.l.l.lll..lll.l...l.llllx',
        'character',
      ),
      ('|.|', 'length'),
      ('${'|' * 35}.', 'end'),
      ('${'|' * 78}.|', 'end'),
    ]) {
      expect(
        (await runErr('postcode', {'code': code, 'mode': 'decode'})).code,
        'error_postcode_$error',
      );
    }
    for (final (length, postal) in [
      ('l80', '9051'),
      ('l30', '90513'),
      ('l36', '9o513'),
    ]) {
      expect(
        (await runErr('postcode', {
          'mode': 'encode',
          'length': length,
          'postal': postal,
        })).code,
        'error_postcode_postal',
      );
    }
  });
}
