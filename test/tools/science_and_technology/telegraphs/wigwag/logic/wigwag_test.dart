import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/wigwag/logic/wigwag.dart';

void main() {
  const code = WigWagCodebook.GENERALSERVICECODE1872;

  test('WigWag: digits 6 and 7 differ', () {
    expect(encodeWigWag('67', code), '23111 22311');
    expect(decodeWigWag([23111, 22311], code), '6 7');
  });

  test('WigWag: unknown characters are skipped', () {
    expect(encodeWigWag('A!B', code), '11 1423');
  });

  test('WigWag: commands', () {
    expect(encodeWigWag('USE LONG POLE AND LARGE FLAG', WigWagCodebook.ORIGINAL), '22221');
    expect(decodeWigWag([22221], WigWagCodebook.ORIGINAL), 'USE LONG POLE AND LARGE FLAG');
    expect(encodeWigWag('SEND FASTER', code), '23111');
  });
}
