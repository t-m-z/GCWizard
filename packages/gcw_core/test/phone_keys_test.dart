// Vanity: die Fälle der alten App, dazu berichtigte und neue.
import 'package:gcw_core/domain/phone_keys/phone_keys.dart';
import 'package:gcw_core/domain/phone_keys/phone_models.dart';
import 'package:gcw_core/domain/phone_keys/phone_words.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _decode = [
  ('nokia_6230_de', '', '', 'Abc'),
  ('simple_space_0', '222 9999999 00 0 11 111 8888', 'CX0 111118', 'ABC'),
  (
    'simple_space_0',
    '* 222 9999999 ## 00 0 11 111 8888 abc',
    'CX0 111118',
    'ABC',
  ),
  ('simple_space_1', '222 9999999 00 0 11 111 8888', 'CX0001 8', 'ABC'),
  (
    'simple_space_1',
    '* 222 9999999 ## 00 0 11 111 8888 abc',
    'CX0001 8',
    'ABC',
  ),
  ('simple_space_hash', '222 9999999 00 0 11 111 8888', 'CX000111118', 'ABC'),
  (
    'simple_space_hash',
    '* 222 9999999 ## 00 0 11 111 8888 abc',
    'CX  000111118',
    'ABC',
  ),
  ('nokia_6230_de', '2', 'A', 'abc'),
  ('nokia_6230_de', '2 22 222 99 999 9999', 'Abcxyz', 'abc'),
  (
    'nokia_6230_de',
    '2 22 222 1111111 2222 3333 99 999 9999',
    'Abc123xyz',
    'abc',
  ),
  ('nokia_6230_de', '2 666 88 7777', 'Aous', 'abc'),
  ('siemens_s55', '2 666 88 7777', 'Aous', 'abc'),
  ('siemens_s55_el', '2 666 88 7777', 'ΑΟΤΨ', 'ABC'),
  ('nokia_6230_de', '88888', 'Ü', 'abc'),
  ('nokia_6230_en', '88888888', 'Ü', 'abc'),
  ('siemens_c75', '222222', 'Æ', 'abc'),
  ('siemens_c75', '2222222', 'Å', 'abc'),
  ('siemens_c75', '22222222', 'A', 'abc'),
  ('siemens_c75', '222222222', 'B', 'abc'),
  ('siemens_c75_tr', '222222', 'Â', 'abc'),
  ('siemens_c75_tr', '2222222', 'A', 'abc'),
  ('siemens_c75_tr', '22222222', 'B', 'abc'),
  ('siemens_c75_tr', '222222222', 'C', 'abc'),
  ('nokia_1650_de_tr', '', '', 'Abc'),
  ('nokia_1650_de_tr', '222', 'C', 'abc'),
  ('nokia_1650_de_tr', '222 333', 'Cf', 'abc'),
  ('nokia_1650_de_tr', '222 333 1', 'Cf.', 'abc'),
  ('nokia_1650_de_tr', '222 333 1 0', 'Cf. ', 'Abc'),
  ('nokia_1650_de_tr', '222 333 1 0 44', 'Cf. H', 'abc'),
  ('nokia_1650_de_tr', '222 333 1 00 44', 'Cf.0h', 'abc'),
  ('nokia_1650_de_tr', '222 333 1 000000 44', 'Cf.\nH', 'abc'),
  ('nokia_3210', '', '', 'abc'),
  ('nokia_3210', '222', 'c', 'abc'),
  ('nokia_3210', '222 333', 'cf', 'abc'),
  ('nokia_3210', '222 333 1', 'cf.', 'abc'),
  ('nokia_3210', '222 333 1 0', 'cf. ', 'abc'),
  ('nokia_3210', '222 333 1 0 44', 'cf. h', 'abc'),
  ('nokia_3210', '222 333 1 00 44', 'cf.0h', 'abc'),
  ('nokia_3210', '222 333 1 000000 44', 'cf.0h', 'abc'),
  ('siemens_s55', '', '', 'Abc'),
  ('siemens_s55', '222', 'C', 'abc'),
  ('siemens_s55', '222 333', 'Cf', 'abc'),
  ('siemens_s55', '222 333 0', 'Cf.', 'abc'),
  ('siemens_s55', '222 333 0 1', 'Cf. ', 'Abc'),
  ('siemens_s55', '222 333 0 1 44', 'Cf. H', 'abc'),
  ('siemens_s55', '222 333 00 1 44', 'Cf, h', 'abc'),
  ('siemens_s55', '222 333 000 1 44', 'Cf? H', 'abc'),
  ('siemens_s55_el', '', '', 'ABC'),
  ('siemens_s55_el', '222', 'C', 'ABC'),
  ('siemens_s55_el', '222 333', 'CΘ', 'ABC'),
  ('siemens_s55_el', '222 333 0', 'CΘ.', 'ABC'),
  ('siemens_s55_el', '222 333 0 1', 'CΘ. ', 'ABC'),
  ('siemens_s55_el', '222 333 0 1 44', 'CΘ. Η', 'ABC'),
  ('siemens_s55_el', '222 333 00 1 44', 'CΘ, Η', 'ABC'),
  ('siemens_s55_el', '222 333 000 1 44', 'CΘ? Η', 'ABC'),
  ('nokia_1650_de_tr', '#', '', 'ABC'),
  ('nokia_1650_de_tr', '##', '', 'abc'),
  ('nokia_1650_de_tr', '# #', '', 'abc'),
  ('nokia_1650_de_tr', '# ##', '', 'Abc'),
  ('nokia_1650_de_tr', '# 222 333', 'CF', 'ABC'),
  ('nokia_1650_de_tr', '# # 222 333', 'cf', 'abc'),
  ('nokia_1650_de_tr', '## # 222 333', 'Cf', 'abc'),
  ('nokia_1650_de_tr', '222 #', 'C', 'ABC'),
  ('nokia_1650_de_tr', '222 # 333', 'CF', 'ABC'),
  ('nokia_1650_de_tr', '222 ## 333', 'Cf', 'abc'),
  ('nokia_1650_de_tr', '222 # # 333', 'Cf', 'abc'),
  ('nokia_1650_de_tr', '222 ## 333 1 0', 'Cf. ', 'Abc'),
  ('nokia_1650_de_tr', '222 ## 333 1 0 44', 'Cf. H', 'abc'),
  ('nokia_1650_de_tr', '222 ## 333 1 0 44 5', 'Cf. Hj', 'abc'),
  ('nokia_1650_de_tr', '222 # 333 1 0', 'CF. ', 'ABC'),
  ('nokia_1650_de_tr', '222 # 333 1 0 44', 'CF. H', 'ABC'),
  ('nokia_1650_de_tr', '222 # 333 1 0 44 5', 'CF. HJ', 'ABC'),
  ('siemens_a65', '', '', 'abc'),
  ('siemens_a65', '#', '', 'Abc'),
  ('siemens_a65', '##', '', '123'),
  ('siemens_a65', '# #', '', '123'),
  ('siemens_a65', '# ##', '', 'abc'),
  ('siemens_a65', '## 222 333', '222333', '123'),
  ('siemens_a65', '# # 222 333', '222333', '123'),
  ('siemens_a65', '## # 222 333', 'cf', 'abc'),
  ('siemens_a65', '222 #', 'c', 'Abc'),
  ('siemens_a65', '222 # 333', 'cF', 'abc'),
  ('siemens_a65', '222 ## 333', 'cf', 'abc'),
  ('siemens_a65', '222 # # 333', 'cf', 'abc'),
  ('siemens_a65', '222 # ##', 'c', 'Abc'),
  ('siemens_a65', '222 ### #', 'c', '123'),
  ('siemens_a65', '222 ### # 333', 'c333', '123'),
  ('siemens_a65', '222 #### 333 ##', 'c333', 'Abc'),
  ('siemens_a65', '222 ## ## 333 ## 44', 'c333H', 'abc'),
  ('siemens_a65', '222 # ### 333 ## 44 #', 'c333H', 'ABC'),
  ('siemens_a65', '222   ###   # 333    ##   44 # 5', 'c333HJ', 'ABC'),
  ('siemens_a65', '222 ### # 333 ## 44 # 5 0', 'c333HJ.', 'ABC'),
  ('siemens_a65', '222 ### # 333 ## 44 # 5 0 #', 'c333HJ.', 'abc'),
  ('siemens_a65', '222 ### # 333 ## 44 # 5 0 # 1', 'c333HJ. ', 'Abc'),
  ('siemens_a65', '222 ### # 333 ## 44 # 5 0 # 1 7777', 'c333HJ. S', 'abc'),
  ('siemens_a65', '222 ### # 333 ## 44 # 5 0 # 1 7777 6', 'c333HJ. Sm', 'abc'),
  (
    'siemens_a65',
    '222 ### # 333 ## 44 # 5 0 # 1 7777 ****',
    'c333HJ. S_',
    'abc',
  ),
  ('samsung_e1120_de', '', '', 'Abc'),
  ('samsung_e1120_de', '*', '', 'ABC'),
  ('samsung_e1120_de', '**', '', 'abc'),
  ('samsung_e1120_de', '222 *', 'C', '123'),
  ('samsung_e1120_de', '222 * 333', 'C333', '123'),
  ('samsung_e1120_de', '222 * * 333', 'CF', 'abc'),
  ('samsung_e1120_de', '222 * * 333 44', 'CFh', 'abc'),
  ('samsung_e1120_de', '#', ' ', 'abc'),
  ('samsung_e1120_de', '##', '  ', 'abc'),
  ('samsung_e1120_de', '222 #', 'C ', 'abc'),
  ('samsung_e1120_de', '222 # 333', 'C f', 'abc'),
  ('samsung_e1120_de', '222 ## 333', 'C  f', 'abc'),
  ('samsung_e1120_de', '222 1 # 333 44', 'C. Fh', 'abc'),
  ('motorola_v600_extended', '00 ## 9999 0 111 # * 0 22 5', '#+! BJ', 'ABC'),
  ('nokia_1650_de_tr', '222 AAA ## 333 a 1 0', 'Cf. ', 'Abc'),
  (
    'siemens_a65',
    '222 ### # &%/()33mmmm3 ## 44 # 5 0 # 1 Abc 7777',
    'c333HJ. S',
    'abc',
  ),
];

/// Das CD930 kennt keine Kleinbuchstaben; statt sie wie die alte App
/// wegzulassen, werden sie groß geschrieben.
const _encode = [
  ('nokia_6230_de', '', '', 'Abc'),
  (
    'simple_space_0',
    ' ABC. DEF0123 ',
    '0 2 22 222 0 3 33 333 00 1 2222 3333 0',
    'ABC',
  ),
  (
    'simple_space_1',
    ' ABC. DEF0123 ',
    '1 2 22 222 1 3 33 333 0 11 2222 3333 1',
    'ABC',
  ),
  (
    'simple_space_hash',
    ' ABC. DEF0123 ',
    '# 2 22 222 # 3 33 333 0 1 2222 3333 #',
    'ABC',
  ),
  ('nokia_6230_de', 'Abc', '2 22 222', 'abc'),
  ('nokia_6230_de', 'AB', '2 # 22', 'ABC'),
  ('nokia_6230_de', 'Abc. Abc', '2 22 222 1 0 2 22 222', 'abc'),
  ('nokia_6230_de', 'AB? AB', '2 # 22 111 0 2 # 22', 'ABC'),
  ('nokia_6230_de', 'abc', '# 2 22 222', 'abc'),
  ('nokia_6230_de', 'Abc. ab2', '2 22 222 1 0 # 2 22 2222', 'abc'),
  ('nokia_6230_de', 'Ab.c ab', '2 22 1 222 0 2 22', 'abc'),
  ('siemens_s35', 'Abc', '2 22 222', 'abc'),
  ('siemens_s35', 'ABC', '2 * 22 * 222', 'abc'),
  ('siemens_s35', 'Abc. Abc', '2 22 222 0000 1 * 2 22 222', 'abc'),
  ('siemens_s35', 'A1B2', '2 11 * 22 2222', 'abc'),
  ('siemens_s35', 'a1B2', '* 2 11 * 22 2222', 'abc'),
  ('motorola_cd930', 'A1B2', '2 111 22 2222', 'ABC'),
  ('motorola_cd930', 'a1B2c', '2 111 22 2222 222', 'ABC'),
  ('motorola_v600_extended', 'Abc', '2 22 222', 'abc'),
  ('motorola_v600_extended', 'AB', '2 0 22', 'abc'),
  ('motorola_v600_extended', 'Abc. Abc', '2 22 222 1 * 2 22 222', 'abc'),
  ('motorola_v600_extended', 'Ab.c aB', '2 22 1 222 * 2 0 22', 'abc'),
  (
    'motorola_v600_extended',
    '%>?A14Bz&%! c',
    '11111111111111111111 1111111111111111111111111111111111 11 0 2 1111111111111111 4444 0 22 9999 1111111111111 11111111111111111111 111 * 00 222',
    'abc',
  ),
  (
    'siemens_c75',
    'Alle meine Entchen',
    '2 555 555 33 1 6 33 444 66 33 1 # 33 66 8 222 44 33 66',
    'abc',
  ),
  ('nokia_6230_de', 'AẄb', '2 22', 'abc'),
];

const _phrases = [
  ('simple_space_0', '0 2 22 222 0 3 33 333 00 1 2222 3333 0', ' ABC DEF0123 '),
  ('simple_space_1', '1 2 22 222 1 3 33 333 0 11 2222 3333 1', ' ABC DEF0123 '),
  (
    'simple_space_hash',
    '# 2 22 222 # 3 33 333 0 1 2222 3333 #',
    ' ABC DEF0123 ',
  ),
  ('nokia_6230_de', '2 22 222', 'Abc'),
  ('nokia_6230_de', '2 # 22', 'AB'),
  ('nokia_6230_de', '2 22 222 1 0 2 22 222', 'Abc. Abc'),
  ('nokia_6230_de', '2 # 22 111 0 2 # 22', 'AB? AB'),
  ('nokia_6230_de', '# 2 22 222', 'abc'),
  ('nokia_6230_de', '2 22 222 1 0 # 2 22 2222', 'Abc. ab2'),
  ('nokia_6230_de', '2 22 1 222 0 2 22', 'Ab.c ab'),
  ('siemens_s35', '2 22 222', 'Abc'),
  ('siemens_s35', '2 * 22 * 222', 'ABC'),
  ('siemens_s35', '2 22 222 0000 1 * 2 22 222', 'Abc. Abc'),
  ('siemens_s35', '2 11 * 22 2222', 'A1B2'),
  ('siemens_s35', '* 2 11 * 22 2222', 'a1B2'),
  ('motorola_cd930', '2 111 22 2222', 'A1B2'),
  ('motorola_cd930', '111 22 2222', '1B2'),
  ('motorola_v600_extended', '2 22 222', 'Abc'),
  ('motorola_v600_extended', '2 0 22', 'AB'),
  ('motorola_v600_extended', '2 22 222 1 * 2 22 222', 'Abc. Abc'),
  ('motorola_v600_extended', '2 22 1 222 * 2 0 22', 'Ab.c aB'),
  (
    'motorola_v600_extended',
    '11111111111111111111 1111111111111111111111111111111111 11 0 2 1111111111111111 4444 0 22 9999 1111111111111 11111111111111111111 111 * 00 222',
    '%>?A14Bz&%! c',
  ),
];

void main() {
  test('Tasten lesen', () {
    for (final (model, input, text, mode) in _decode) {
      expect(decodePhoneKeys(input, phoneModels[model]!), (
        text: text,
        mode: mode,
      ), reason: '$model $input');
    }
  });

  test('Tasten schreiben', () {
    for (final (model, input, text, mode) in _encode) {
      expect(encodePhoneKeys(input, phoneModels[model]!), (
        text: text,
        mode: mode,
      ), reason: '$model $input');
    }
  });

  test('weitere Fälle der alten App', () {
    for (final (model, input, text) in _phrases) {
      expect(
        decodePhoneKeys(input, phoneModels[model]!).text,
        text,
        reason: '$model $input',
      );
    }
  });

  test('zwei Leerzeichen am Stück zählen wie zwei einzelne', () {
    final razr = phoneModels['motorola_razr_v3_de']!;
    expect(decodePhoneKeys('**', razr), decodePhoneKeys('* *', razr));
    expect(decodePhoneKeys('**', razr).mode, 'Abc');
  });

  test('jeder Zustand hat einen Übergang, alle Ziele gibt es', () {
    for (final MapEntry(:key, value: model) in phoneModels.entries) {
      expect(model.states, contains(model.start), reason: key);
      for (final next in model.states.values) {
        expect(next, contains('x'), reason: key);
        for (final target in next.values) {
          expect(model.states, contains(target), reason: '$key $target');
        }
      }
    }
  });

  test('geschriebener Text kommt beim Lesen wieder heraus', () {
    for (final MapEntry(:key, value: model) in phoneModels.entries) {
      for (final chars in model.keys.values.expand((keys) => keys.values)) {
        final typed = encodePhoneKeys(chars, model).text;
        if (typed.contains('□')) continue;
        expect(decodePhoneKeys(typed, model).text, chars, reason: key);
      }
    }
  });

  test('Einzeltasten', () {
    final model = phoneModels['simple_space_0']!;
    expect(singlePhoneKeys('ABC xyz', model), '2220999');
    expect(singlePhoneKeys('Süd', model), '7833');
    expect(singlePhoneKeys('', model), '');
  });

  test('Ziffern der Zahlwörter', () {
    expect(phoneDigits('NINE'), '6463');
    expect(phoneDigits('PÓŁNOC'), '765662');
    expect(phoneDigits('FÜNF'), '3863');
    for (final words in phoneWords.values) {
      final digits = [for (final (word, _) in words) phoneDigits(word)];
      expect(digits.toSet(), hasLength(words.length));
      expect(digits.join(), matches(RegExp(r'^[2-9]+$')));
    }
  });

  List<String> find(String digits, String language) => [
    for (final (digits: _, :word, value: _) in findPhoneWords(
      digits,
      language,
    ).found)
      word,
  ];

  test('Zahlwörter suchen', () {
    expect(find('8437676386', 'german'), ['VIER', '', '', 'NEUN']);
    expect(find('6855 84733 33473', 'french'), [
      '',
      '',
      '',
      '',
      '',
      '',
      '',
      '',
      '',
      'DEGRÉ',
    ]);
    expect(find('3467199340737', 'german'), ['EINS', 'ZWEI', '', '', '']);
    final result = findPhoneWords('3467 7833467', 'german');
    expect(result.found.single.word, 'EINS');
    expect([for (final word in result.ambiguous) word.word], ['SUED', 'SÜD']);
    expect(find('783 3467', 'german'), ['SÜD', 'EINS']);
  });

  test('Tools', () async {
    expect(
      (await runOk('vanity_multitap', {
        'input': '22 2 1',
        'mode': 'decode',
      })).copy,
      'BA1',
    );
    final phone = (await runOk('vanity_multitap', {
      'input': 'AB',
      'model': 'nokia_6230_de',
    })) as SectionsOutput;
    expect([for (final s in phone.sections) s.output.copy], ['2 # 22', 'ABC']);
    expect(
      (await runOk('vanity_singletap', {'input': 'a b', 'space': 'hash'})).copy,
      '2#2',
    );
    final list = (await runOk('vanity_words_list', {
      'language': 'norwegian',
    })) as TableOutput;
    expect(list.rows.first, ['6855', 'NULL', '0']);
    final search = (await runOk('vanity_words_search', {
      'input': '667303863099342',
    })) as SectionsOutput;
    expect(search.sections.first.output.copy, 'N 52.');
  });
}
