// Läufe der Telegrafen und Segmentanzeigen.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<SectionsOutput> _run(String id, Map<String, Object?> values) async =>
    await runOk(id, values) as SectionsOutput;

String _text(SectionsOutput output, [int section = 0]) =>
    (output.sections[section].output as TextOutput).value;

int _signs(SectionsOutput output) => output.sections
    .map((s) => s.output)
    .whereType<SceneOutput>()
    .single
    .scenes
    .length;

void main() {
  const cases = [
    ('telegraph_murray', 'NORD', '1246 46 2456 12356', <String, Object?>{}),
    ('telegraph_murray', 'WXZ', '15 1345 1356', {'code': 'royal_navy'}),
    ('telegraph_murray', '23', '3456 2345', {'code': 'roucoux'}),
    ('telegraph_pasley', 'AN 1', '7 67 - 26 7', <String, Object?>{}),
    ('telegraph_popham', 'A7Z', 'a 1a 4f', <String, Object?>{}),
    ('telegraph_steinheil', 'ESCH7', 'e bdeg cefh', <String, Object?>{}),
    ('semaphore_telegraph', 'J 1', 'l1r3 l5r5 l1r2 l4r5', <String, Object?>{}),
    ('segmentdisplay_7segments', '10', 'bc abcdef', <String, Object?>{}),
  ];
  for (final (id, text, codes, more) in cases) {
    test('$id: $text', () async {
      final encoded = await _run(id, {
        'mode': 'encode',
        'input': text,
        ...more,
      });
      expect(_text(encoded), codes);
      expect(_signs(encoded), codes.split(' ').length);
      final decoded = await _run(id, {
        'mode': 'decode',
        'segments': codes,
        ...more,
      });
      expect(_text(decoded), text);
      expect(_signs(decoded), codes.split(' ').length);
    });
  }

  for (final id in ['segmentdisplay_14segments', 'segmentdisplay_16segments']) {
    test('$id hin und zurück', () async {
      final encoded = await _run(id, {'mode': 'encode', 'input': 'GC 42'});
      final decoded = await _run(id, {
        'mode': 'decode',
        'segments': _text(encoded),
      });
      expect(_text(decoded), 'GC 42');
    });
  }

  test('weitere Bedeutungen stehen in einer Tabelle', () async {
    final output = await _run('telegraph_steinheil', {
      'mode': 'decode',
      'segments': 'a a e',
    });
    final table = output.sections.last.output as TableOutput;
    expect(table.rows.first, ['a', 'J, I']);
  });

  test('Unlesbares nennt das Zeichen und die Segmente', () async {
    final error = await runErr('telegraph_murray', {
      'mode': 'decode',
      'segments': '12 789',
    });
    expect(error.code, 'error_display_unreadable');
    expect(error.fields['sign'], '789');
  });
}
