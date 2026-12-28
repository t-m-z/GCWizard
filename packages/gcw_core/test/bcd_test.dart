// BCD-Codes (Fälle aus der alten App, dazu Eingaben ohne Lücken).
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/bcd/definition.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> run(String mode, String member, String input) async =>
      (await runOk('bcd', {
        'mode': mode,
        'member': member,
        'input': input,
      })).copy;

  for (final (member, input, expected) in const [
    ('original', '', ''),
    ('original', '19 68', '0001 1001 0110 1000'),
    ('original', '2ab2', '0010 0010'),
    ('original', 'Haus', ''),
    ('aiken', '', ''),
    ('aiken', '19 68', '0001 1111 1100 1110'),
    ('aiken', '2ab2', '0010 0010'),
    ('aiken', 'Haus', ''),
    ('libawcraig', '', ''),
    ('libawcraig', '19 68', '00001 10000 11110 11000'),
    ('libawcraig', '2ab2', '00011 00011'),
    ('libawcraig', 'Haus', ''),
    ('stibitz', '', ''),
    ('stibitz', '19 68', '0100 1100 1001 1011'),
    ('stibitz', '2ab2', '0101 0101'),
    ('stibitz', 'Haus', ''),
    ('gray', '', ''),
    ('gray', '19 68', '0001 1101 0101 1100'),
    ('gray', '2ab2', '0011 0011'),
    ('gray', 'Haus', ''),
    ('glixon', '', ''),
    ('glixon', '19 68', '0001 1000 0101 1100'),
    ('glixon', '2ab2', '0011 0011'),
    ('glixon', 'Haus', ''),
    ('obrien', '', ''),
    ('obrien', '19 68', '0011 1001 1110 1011'),
    ('obrien', '2ab2', '0010 0010'),
    ('obrien', 'Haus', ''),
    ('petherick', '', ''),
    ('petherick', '19 68', '0001 1101 1010 1001'),
    ('petherick', '2ab2', '0011 0011'),
    ('petherick', 'Haus', ''),
    ('tompkins', '', ''),
    ('tompkins', '19 68', '0011 1010 1101 1011'),
    ('tompkins', '2ab2', '0111 0111'),
    ('tompkins', 'Haus', ''),
    ('hamming', '', ''),
    ('hamming', '19 68', '0000111 1001100 0110011 1001011'),
    ('hamming', '2ab2', '0011001 0011001'),
    ('hamming', 'Haus', ''),
    ('biquinary', '', ''),
    ('biquinary', '19 68', '1000010 0110000 0100010 0101000'),
    ('biquinary', '2ab2', '1000100 1000100'),
    ('biquinary', 'Haus', ''),
    ('one_of_ten', '', ''),
    ('one_of_ten', '19 68', '0000000010 1000000000 0001000000 0100000000'),
    ('one_of_ten', '2ab2', '0000000100 0000000100'),
    ('one_of_ten', 'Haus', ''),
    ('two_of_five', '', ''),
    ('two_of_five', '19 68', '00101 11000 10001 10100'),
    ('two_of_five', '2ab2', '00110 00110'),
    ('two_of_five', 'Haus', ''),
    ('two_of_five_postnet', '', ''),
    ('two_of_five_postnet', '19 68', '00011 10100 01100 10010'),
    ('two_of_five_postnet', '2ab2', '00101 00101'),
    ('two_of_five_postnet', 'Haus', ''),
    ('two_of_five_planet', '', ''),
    ('two_of_five_planet', '19 68', '11100 01011 10011 01101'),
    ('two_of_five_planet', '2ab2', '11010 11010'),
    ('two_of_five_planet', 'Haus', ''),
  ]) {
    test('encode $member „$input“', () async {
      expect(await run('encode', member, input), expected);
    });
  }

  for (final (member, input, expected) in const [
    ('original', '', ''),
    ('original', '0001 1001 0110 1000', '1968'),
    ('original', '0010 0010', '22'),
    ('original', 'Haus', ''),
    ('aiken', '', ''),
    ('aiken', '0001 1111 1100 1110', '1968'),
    ('aiken', '0010 0010', '22'),
    ('aiken', 'Haus', ''),
    ('libawcraig', '', ''),
    ('libawcraig', '00001 10000 11110 11000', '1968'),
    ('libawcraig', '00011 00011', '22'),
    ('libawcraig', 'Haus', ''),
    ('stibitz', '', ''),
    ('stibitz', '0100 1100 1001 1011', '1968'),
    ('stibitz', '0101 0101', '22'),
    ('stibitz', 'Haus', ''),
    ('gray', '', ''),
    ('gray', '0001 1101 0101 1100', '1968'),
    ('gray', '0011 0011', '22'),
    ('gray', 'Haus', ''),
    ('glixon', '', ''),
    ('glixon', '0001 1000 0101 1100', '1968'),
    ('glixon', '0011 0011', '22'),
    ('glixon', 'Haus', ''),
    ('obrien', '', ''),
    ('obrien', '0011 1001 1110 1011', '1968'),
    ('obrien', '0010 0010', '22'),
    ('obrien', 'Haus', ''),
    ('petherick', '', ''),
    ('petherick', '0001 1101 1010 1001', '1968'),
    ('petherick', '0011 0011', '22'),
    ('petherick', 'Haus', ''),
    ('tompkins', '', ''),
    ('tompkins', '0011 1010 1101 1011', '1968'),
    ('tompkins', '0111 0111', '22'),
    ('tompkins', 'Haus', ''),
    ('hamming', '', ''),
    ('hamming', '0000111 1001100 0110011 1001011', '1968'),
    ('hamming', '0011001 0011001', '22'),
    ('hamming', 'Haus', ''),
    ('biquinary', '', ''),
    ('biquinary', '1000010 0110000 0100010 0101000', '1968'),
    ('biquinary', '1000100 1000100', '22'),
    ('biquinary', 'Haus', ''),
    ('one_of_ten', '', ''),
    ('one_of_ten', '0000000010 1000000000 0001000000 0100000000', '1968'),
    ('one_of_ten', '0000000100 0000000100', '22'),
    ('one_of_ten', 'Haus', ''),
    ('two_of_five', '', ''),
    ('two_of_five', '00101 11000 10001 10100', '1968'),
    ('two_of_five', '00110 00110', '22'),
    ('two_of_five', 'Haus', ''),
    ('two_of_five_postnet', '', ''),
    ('two_of_five_postnet', '00011 10100 01100 10010', '1968'),
    ('two_of_five_postnet', '00101 00101', '22'),
    ('two_of_five_postnet', 'Haus', ''),
    ('two_of_five_planet', '', ''),
    ('two_of_five_planet', '11100 01011 10011 01101', '1968'),
    ('two_of_five_planet', '11010 11010', '22'),
    ('two_of_five_planet', 'Haus', ''),
  ]) {
    test('decode $member „$input“', () async {
      expect(await run('decode', member, input), expected);
    });
  }

  test('jedes Mitglied: hin und zurück, auch ohne Leerzeichen', () async {
    for (final Choice(:id) in (bcdDefinition.body as FamilyBody).members) {
      final code = (await run('encode', id, '0123456789'))!;
      expect(await run('decode', id, code), '0123456789', reason: id);
      final bits = code.replaceAll(' ', '');
      expect(await run('decode', id, bits), '0123456789', reason: id);
    }
  });

  test('unbekannte und unvollständige Codes entfallen', () async {
    expect(await run('decode', 'original', '0001 1111 1001 10'), '19');
  });
}
