// Affine Chiffre (Fälle aus der alten App).
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> run(String mode, String input, int a, int b) async {
    final values = {'mode': mode, 'input': input, 'key_a': '$a', 'key_b': b};
    return (await runOk('affine', values)).copy;
  }

  test('encode', () async {
    expect(await run('encode', '', 1, 0), '');
    expect(await run('encode', 'Hallo', 11, 5), 'EFWWD');
    expect(await run('encode', 'Nummer 123 kommt', 17, 10), 'XMGGAN  YOGGV');
  });

  test('decode', () async {
    expect(await run('decode', '', 1, 0), '');
    expect(await run('decode', 'efWwd', 11, 5), 'HALLO');
    expect(await run('decode', 'XMGGAN YOGGV', 17, 10), 'NUMMER KOMMT');
  });

  test('jeder Schlüssel ist umkehrbar', () async {
    const text = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (final a in [1, 3, 5, 7, 9, 11, 15, 17, 19, 21, 23, 25]) {
      final cipher = await run('encode', text, a, 7);
      expect(await run('decode', cipher!, a, 7), text, reason: 'a = $a');
    }
  });
}
