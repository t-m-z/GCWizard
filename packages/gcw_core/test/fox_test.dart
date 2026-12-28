// Fox-Code (Fälle aus der alten App).
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> run(String mode, String input) async =>
      (await runOk('fox', {'mode': mode, 'input': input})).copy;

  for (final (input, expected) in const [
    ('', ''),
    ('ABC XYZ', '11 12 13 39 36 37 38'),
    ('AbcxyZ', '11 12 13 36 37 38'),
    ('ABC123XYZ', '11 12 13 36 37 38'),
  ]) {
    test('encode „$input“', () async {
      expect(await run('encode', input), expected);
    });
  }

  for (final (input, expected) in const [
    ('', ''),
    ('11 12 13 39 36 37 38', 'ABC XYZ'),
    ('1112133637383', 'ABCXYZ'),
    ('111214463738', 'ABDYZ'),
    ('1112144637ab', 'ABDY'),
  ]) {
    test('decode „$input“', () async {
      expect(await run('decode', input), expected);
    });
  }
}
