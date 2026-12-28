// Chiffrierscheibe (Fälle aus der alten App).
import 'package:gcw_core/tools/crypto/cipherwheel/codec.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  Future<String?> run(Map<String, Object?> values) async =>
      (await runOk('cipherwheel', values)).copy;

  for (final key in [0, 1, 8, 26]) {
    test('Schlüssel $key', () {
      final numbers = [for (var i = 0; i < 26; i++) (i + key + 25) % 26 + 1];
      expect(encodeCipherWheel(alphabet, key), numbers);
      expect(decodeCipherWheel(numbers.join(' '), key), alphabet);
    });
  }

  test('Text und Zahlen', () async {
    expect(await run({'input': ''}), '');
    expect(await run({'input': 'a-Z ä1'}), '1 26');
    expect(await run({'input': 'ABCTUV', 'value': 8}), '8 9 10 1 2 3');
    expect(await run({'mode': 'decode', 'input': '1, 2;27 0'}), 'ABAZ');
    expect(
      await run({'mode': 'decode', 'input': '99999999999999999999999'}),
      hasLength(1),
    );
  });

  test('jeder Buchstabe kann die Stellung nennen', () async {
    // C = 1 heißt A = 25.
    const wheel = {'letter': 'c', 'value': 1};
    expect(await run({'input': 'ABC', ...wheel}), '25 26 1');
    expect(await run({'mode': 'decode', 'input': '25 26 1', ...wheel}), 'ABC');
  });

  test('ein Buchstabe von A bis Z', () async {
    for (final letter in ['', 'AB', '1', 'Ä']) {
      final error = await runErr('cipherwheel', {
        'input': 'A',
        'letter': letter,
      });
      expect(error.code, 'error_cipherwheel_letter');
      expect(error.fields['field'], 'letter');
    }
  });
}
