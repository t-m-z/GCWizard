// Gray-Code (Fälle aus der alten App).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<List<String?>> run(String mode, String base, String input) async {
    final values = {'mode': mode, 'base': base, 'input': input};
    final output = await runOk('gray', values);
    return output is SectionsOutput
        ? [for (final s in output.sections) s.output.copy]
        : [output.copy];
  }

  /// Zahl dezimal und binär, ihr Gray-Code dezimal und binär.
  for (final (decimal, binary, grayDecimal, grayBinary) in const [
    ('99', '1100011', '82', '1010010'),
    ('4', '100', '6', '110'),
    ('0', '0', '0', '0'),
    ('1', '1', '1', '1'),
    (
      '4 10 11 78912 2312 1238912',
      '100 1010 1011 10011010001000000 100100001000 100101110011110000000',
      '6 15 14 110176 3468 1807424',
      '110 1111 1110 11010111001100000 110110001100 110111001010001000000',
    ),
    (
      '4564891150054051545016854805445018545108480',
      '1101000110011100000010011001111110000000110000011001010101000011010111'
          '1001000010011110000001111111001110100011111000110001010100110110000000'
          '00',
      '4035923437030429023638392334595790158671104',
      '1011100101010010000011010101000001000000101000010101111111100010111100'
          '0101100011010001000001000000101001110010000100101001111110101101000000'
          '00',
    ),
  ]) {
    test('$decimal ↔ $grayDecimal', () async {
      final number = [decimal, binary];
      final gray = [grayDecimal, grayBinary];
      expect(await run('encode', 'decimal', decimal), gray);
      expect(await run('encode', 'binary', binary), gray);
      expect(await run('decode', 'decimal', grayDecimal), number);
      expect(await run('decode', 'binary', grayBinary), number);
    });
  }

  test('andere Zeichen trennen Zahlen', () async {
    expect(await run('encode', 'decimal', ''), ['']);
    expect(await run('encode', 'decimal', '-1'), ['1', '1']);
    const mixed = 'a/12310&/((AbBa91AN 17812 /!"89 8. -7';
    expect(
      (await run('encode', 'decimal', mixed)).first,
      '10269 118 26462 117 12 4',
    );
    expect(await run('encode', 'binary', mixed), ['1 3 1 1 1', '1 11 1 1 1']);
  });
}
