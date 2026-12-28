// Caesar-Chiffre. Die alte App hatte Tests nur für die Rotation selbst
// (`domain/rotation_test.dart`).
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> run(Map<String, Object?> values) async =>
      (await runOk('caesar', values)).copy;

  test('Startwert 13', () async {
    expect(await run({'input': 'Abc Xyz 1'}), 'Nop Klm 1');
    expect(await run({'mode': 'decode', 'input': 'Nop Klm 1'}), 'Abc Xyz 1');
  });

  test('decode verschiebt zurück', () async {
    expect(await run({'input': 'ABC', 'key': 3}), 'DEF');
    expect(await run({'mode': 'decode', 'input': 'DEF', 'key': 3}), 'ABC');
    expect(await run({'input': 'ABC', 'key': -1}), 'ZAB');
    expect(await run({'input': 'ABC', 'key': 27}), 'BCD');
  });
}
