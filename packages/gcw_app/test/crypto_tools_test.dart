// Rauchtest der einfachen Krypto-Tools: Seite öffnen, rechnen, Ergebnis und
// Feldfehler sehen. Die Fälle der Logik stehen in `gcw_core/test`.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';

import 'support/pump.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    String id,
    Map<String, Object?> values,
  ) async {
    await pumpTool(tester, id, values: values);
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();
  }

  for (final (id, values, expected) in const [
    ('abaddon', {'input': 'A'}, ['¥¥µ']),
    ('affine', {'input': 'Hallo', 'key_a': '11', 'key_b': '5'}, ['EFWWD']),
    ('amsco', {'input': 'Example', 'key': '21'}, ['XAPLEME', 'Used grid']),
    ('atbash', {'input': 'ABD'}, ['ZYW']),
    ('avemaria', {'input': 'AB'}, ['deus creator']),
    ('bcd', {'member': 'aiken', 'input': '19'}, ['0001 1111']),
    ('burrowswheeler', {'input': 'Ananas'}, ['snnAaa', 'Index']),
    ('caesar', {'input': 'ABC'}, ['NOP']),
    ('cipherwheel', {'input': 'ABT', 'value': '8'}, ['8 9 1']),
    ('fox', {'input': 'FOX'}, ['16 26 36']),
    ('gray', {'input': '4'}, ['6', '110']),
    ('base', {'member': 'base32', 'input': 'foo'}, ['MZXW6===']),
    ('rotation', {'member': 'rot18', 'input': 'aBc123'}, ['nOp678']),
  ]) {
    testWidgets('$id rechnet live', (tester) async {
      await open(tester, id, values);
      for (final text in expected) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('falscher Schlüssel wird am Feld gemeldet (UI-025)', (
    tester,
  ) async {
    await open(tester, 'amsco', {'input': 'Example', 'key': '13'});
    expect(find.textContaining('Each digit from 1'), findsWidgets);
  });
}
