// NAV-031/032, TOOL-052, TOOL-051: Vorschau, QR-Grenze, opensTools.
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import '../tool/gen.dart' show openedToolIds;
import 'support/run_tool.dart';

extension on Result<FieldValues> {
  FieldValues get checked => (this as Ok<FieldValues>).value;
}

const _def = ToolDefinition(
  id: 'x_preview',
  titleKey: 'x',
  category: 'test',
  body: FormBody([FieldSpec('input', 'x.input', TextFieldKind())]),
);

final class _OwnPreviewTool extends CalcTool<String> {
  const _OwnPreviewTool();
  static var runs = 0;
  @override
  ToolDefinition get definition => _def;
  @override
  String create(FieldValues values) => values.text('input');
  @override
  TabPreview? preview(String model) => TabPreview('eigen', subtitle: model);
  @override
  Result<ToolOutput> run(String model, RunContext ctx) {
    runs++;
    return Ok(TextOutput(model));
  }
}

void main() {
  test('Vorrang: Tool.preview vor Standard, kein Lauf (NAV-031, TOOL-052)', () {
    const entry = ToolEntry(_OwnPreviewTool());
    final p = entry.previewFor({'input': 'abc'}, title: 'T');
    expect(p.title, 'eigen');
    expect(p.subtitle, 'abc');
    expect(_OwnPreviewTool.runs, 0);
    // ungültige Werte → Standard statt Fehler
    expect(entry.previewFor({'input': 5}, title: 'T').title, 'T');
  });
  group('Standardvorschau (NAV-031 c)', () {
    test('Titel, erster Text, Ergebnis', () {
      final p = defaultPreview(
        title: 'ROT-13',
        firstText: 'Hallo',
        resultDisplay: 'Uryyb',
      );
      expect(p.title, 'ROT-13');
      expect(p.subtitle, 'Hallo');
      expect(p.lines, ['Uryyb']);
    });
    test('ohne Ergebnis: keine Zeile, lange Texte gekürzt', () {
      final p = defaultPreview(title: 'T', firstText: 'x' * 200);
      expect(p.lines, isEmpty);
      expect(p.subtitle!.length, 60);
      expect(defaultPreview(title: 'T', firstText: '  ').subtitle, isNull);
    });
    test('Zeilenumbrüche werden zu einem Leerzeichen', () {
      final p = defaultPreview(title: 'T', resultDisplay: 'a\n\nb');
      expect(p.lines, ['a b']);
    });
  });

  test(
    'Tool.preview ist standardmäßig null und startet keinen Lauf (TOOL-052)',
    () {
      final entry = toolEntries.firstWhere((e) => e.id == 'rotation_rot13');
      final tool = entry.tool as CodecTool<Object?>;
      final model = tool.create(
        validateValues(
          entry.definition.body.fields,
          {'input': 'A'},
          codec: true,
          catalogs: catalogs,
        ).checked,
      );
      expect(tool.preview(model), isNull);
    },
  );

  group('fitsQr (NAV-032)', () {
    test('Grenze in UTF-8-Bytes', () {
      expect(qrMaxBytes, 1000);
      expect(fitsQr('a' * 1000), isTrue);
      expect(fitsQr('a' * 1001), isFalse);
    });
    test('Mehrbyte-Zeichen zählen als Bytes, nicht als Zeichen', () {
      expect(fitsQr('ä' * 500), isTrue);
      expect(fitsQr('ä' * 501), isFalse);
    });
  });

  group('opensTools (TOOL-051, NAV-023)', () {
    test('Parser liest IDs', () {
      expect(openedToolIds("x: 1, opensTools: ['a', 'b'],"), ['a', 'b']);
      expect(openedToolIds('const ToolDefinition(id: "x")'), isEmpty);
    });
    test('alle Ziele existieren, keine Selbstreferenz', () {
      final ids = {for (final d in toolDefinitions) d.id};
      for (final d in toolDefinitions) {
        for (final target in d.opensTools) {
          expect(ids, contains(target), reason: ' → ');
          expect(target, isNot(d.id));
        }
      }
    });
    test(
      'Beispiel: alphabet_values bietet ROT-13 an, Aktion ist deklariert',
      () async {
        final definition = toolDefinitions.firstWhere(
          (d) => d.id == 'alphabet_values',
        );
        expect(definition.opensTools, ['rotation_rot13']);
        final entry = toolEntries.firstWhere((e) => e.id == 'alphabet_values');
        final output = await runOk('alphabet_values', {'input': 'HAL'});
        final tool = entry.tool as CodecTool<Object?>;
        final model = tool.create(
          validateValues(codec: true, definition.body.fields, {
            'input': 'HAL',
            'alphabet': 'az',
          }, catalogs: catalogs).checked,
        );
        final actions = tool.openActions(model, output);
        expect(actions, [
          const OpenToolAction('rotation_rot13', {'input': 'HAL'}),
        ]);
        for (final a in actions) {
          expect(definition.opensTools, contains(a.toolId));
        }
      },
    );
  });
}
