// Abaddon-Code: Text ↔ Dreiergruppen (Fälle aus der alten App).
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> run(String mode, String input, [String chars = '¥µþ']) async {
    final [yen, my, thorn] = chars.split('');
    final output = await runOk('abaddon', {
      'mode': mode,
      'input': input,
      'yen': yen,
      'my': my,
      'thorn': thorn,
    });
    return output.copy;
  }

  for (final (input, chars, expected) in const [
    ('', '¥µþ', ''),
    ('A', '¥µþ', '¥¥µ'),
    ('anz', '¥µþ', '¥¥µ¥¥þþ¥þ'),
    ('A N Z', '¥µþ', '¥¥µ¥µµ¥¥þ¥µµþ¥þ'),
    ('1A n §%/', '¥µþ', '¥¥µ¥µµ¥¥þ¥µµ'),
    ('¥µþ', '¥µþ', ''),
    ('ä', '¥µþ', '¥¥µµ¥µ'),
    ('ANZ', '012', '001002202'),
    ('ANZ', 'abc', 'aabaaccac'),
  ]) {
    test('encode „$input“ mit $chars', () async {
      expect(await run('encode', input, chars), expected);
    });
  }

  for (final (input, chars, expected) in const [
    ('', '¥µþ', ''),
    ('123¥412¥6µ737', '¥µþ', 'A'),
    ('¥¥µ¥µµ¥¥þ¥µµþ¥þ', '¥µþ', 'A N Z'),
    ('¥¥', '¥µþ', ''),
    ('¥¥µ¥¥þþ¥þ', '012', 'ANZ'),
    ('001002202', '012', 'ANZ'),
    (r'--\--..-.', r'-\.', 'ANZ'),
    (']][]]||]|', '][|', 'ANZ'),
  ]) {
    test('decode „$input“ mit $chars', () async {
      expect(await run('decode', input, chars), expected);
    });
  }

  test('jedes Feld braucht genau ein Zeichen', () async {
    for (final value in ['', 'ab']) {
      final error = await runErr('abaddon', {'input': 'A', 'my': value});
      expect(error.code, 'error_abaddon_character');
      expect(error.fields['field'], 'my');
    }
  });
}
