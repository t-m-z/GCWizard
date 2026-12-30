// Beschriftung der Richtungen (`ToolDefinition.codecLabels`).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/l10n.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

void main() {
  test('Alle Paare haben Texte, nur Codec-Tools nennen eines', () async {
    await ensureLocale('de');
    for (final tool in toolDefinitions) {
      final labels = tool.codecLabels;
      if (!tool.codec) expect(labels, CodecLabels.cipher, reason: tool.id);
      for (final locale in ['en', 'de']) {
        for (final key in [labels.encodeKey, labels.decodeKey]) {
          expect(tr(locale, key), isNot(key), reason: '$locale ${tool.id}');
        }
      }
    }
  });

  testWidgets('Der Umschalter nutzt sie, der Wert bleibt decode', (
    tester,
  ) async {
    await pumpTool(
      tester,
      'romannumbers',
      values: {'input': 'XII'},
      size: const Size(360, 1400),
    );
    expect(find.text('Decode'), findsNothing);
    await chooseDirection(tester, 'Roman → 123');
    await run(tester);
    expect(
      tester
          .widget<SelectableText>(find.byKey(const ValueKey('result')).first)
          .data,
      '12',
    );
  });

  for (final id in [
    'alphabet_number_systems',
    'urwigo_hashbreaker',
    'magic_eye',
  ]) {
    testWidgets('Große Schrift auf dem Handy: $id', (tester) async {
      await pumpTool(
        tester,
        id,
        locale: 'de',
        size: const Size(360, 2000),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
