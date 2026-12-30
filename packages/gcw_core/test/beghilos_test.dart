// Beghilos: Wort ↔ Ziffern (Fälle aus der alten App) und die Anzeige dazu.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/domain/segment_display/beghilos.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  /// Ziffern, Wort, Variante „6 ↔ 9“.
  const toWord = [
    ('7718', 'BILL', false),
    ('7353', 'ESEL', false),
    ('351073', 'ELOISE', false),
    ('. 2507146938', 'BEGghILOSZ .', false),
    ('9', 'G', false),
    ('6', 'g', false),
    ('g', '', false),
    ('G', '', false),
    ('96', 'gG', false),
    ('96Gg', 'gG', false),
    ('9', '6', true),
    ('6', '9', true),
    ('g', '', true),
    ('G', '', true),
    ('96', '96', true),
    ('96Gg', '96', true),
  ];
  for (final (digits, word, nineToSix) in toWord) {
    test('$digits → $word, 6 ↔ 9: $nineToSix', () {
      expect(decodeBeghilos(digits, nineToSix: nineToSix), word);
    });
  }

  const toDigits = [
    ('BILL', '7718', false),
    ('ESEL', '7353', false),
    ('ELOISE', '351073', false),
    ('BEGghILOSZ .', '. 2507146938', false),
    ('beHilosz', '25071438', false),
    ('G', '9', false),
    ('g', '6', false),
    ('6', '', false),
    ('9', '', false),
    ('gG', '96', false),
    ('gG96', '96', false),
    ('6', '9', true),
    ('9', '6', true),
    ('g', '6', true),
    ('G', '9', true),
    ('96', '96', true),
    ('gG', '96', true),
    ('96Gg', '6996', true),
    ('6996', '9669', true),
  ];
  for (final (word, digits, nineToSix) in toDigits) {
    test('$word → $digits, 6 ↔ 9: $nineToSix', () {
      expect(encodeBeghilos(word, nineToSix: nineToSix), digits);
    });
  }

  group('Tool', () {
    List<String> lit(PainterScene scene) => [
      for (final shape in scene.shapes)
        if (shape.tone == PainterTone.active) shape.id!,
    ];

    Future<SceneOutput> display(Map<String, Object?> values) async {
      final output = await runOk('beghilos', values) as SectionsOutput;
      return output.sections.last.output as SceneOutput;
    }

    test(
      'Text zum Kopieren, Anzeige auf dem Kopf von rechts gelesen',
      () async {
        const values = {'mode': 'decode', 'input': '718'};
        final output = await runOk('beghilos', values) as SectionsOutput;
        expect(output.copy, 'BIL');
        final turned = await display(values);
        expect(turned.display, '718');
        expect(turned.scenes, hasLength(3));
        expect(lit(turned.scenes.last), ['a', 'b', 'c']); // die 7
        // Segment a liegt nach dem Drehen unten.
        expect(turned.scenes.last.hitTest(45, 97), 'a');

        final upright = await display({...values, 'upside_down': false});
        expect(lit(upright.scenes.first), ['a', 'b', 'c']);
        expect(upright.scenes.first.hitTest(30, 2), 'a');
      },
    );

    test('kein bekanntes Zeichen: leeres Ergebnis ohne Anzeige', () async {
      final output = await runOk('beghilos', {'mode': 'encode', 'input': 'x'});
      expect(output, isA<TextOutput>());
      expect(output.copy, isEmpty);
    });
  });
}
