// Atbasch (Fälle aus der alten App).
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  for (final (input, alphabet, expected) in const [
    ('', 'modern', ''),
    ('ABCXYZ', 'modern', 'ZYXCBA'),
    ('AbcxyZ', 'modern', 'ZYXCBA'),
    ('ABC123XYZ', 'modern', 'ZYX123CBA'),
    ('ÄÖÜæß', 'modern', 'ZVLVFVZVHH'),
    ('árvíztűrőtükörfúrógép', 'modern', 'ZIERAGFILGFVPLVIUFILTVK'),
    ('', 'historic', ''),
    ('BTTRGTTK', 'historic', 'S(A|N)(A|N)GR(A|N)(A|N)L'),
    ('SANGRAAL', 'historic', 'BTTRGTTK'),
  ]) {
    test('$alphabet: „$input“', () async {
      final values = {'input': input, 'alphabet': alphabet};
      expect((await runOk('atbash', values)).copy, expected);
    });
  }

  test('Startwert ist das moderne Alphabet', () async {
    expect((await runOk('atbash', {'input': 'ABC'})).copy, 'ZYX');
  });
}
