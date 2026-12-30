// Farbtools öffnen sich gegenseitig mit gültigen Werten.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  test('Farbräume → Listen: die ähnlichsten Farben', () async {
    final actions = (await loadTool('colors')).openActionsFor({
      'space': 'rgb',
      'value': '255, 128, 0',
    }, const TextOutput(''));
    expect(
      [for (final a in actions) a.toolId],
      ['ralcolorcodes', 'pantonecolorcodes', 'xkcdcolorcodes'],
    );
    for (final action in actions) {
      expect(action.values, {'search': '#FF8000'});
      final output = await runOk(action.toolId, action.values);
      expect(
        (output as SectionsOutput).sections.single.labelKey,
        'colors.similar',
      );
    }
  });

  test('Zufällige Farbe → Farbräume', () async {
    final output = await runOk('randomizer_color', {'seed': 7});
    final [action] = (await loadTool('randomizer_color'))
        .openActionsFor({'seed': 7}, output);
    final opened = await runOk(action.toolId, action.values);
    String hex(ToolOutput output, String key) => (output as SectionsOutput)
        .sections
        .firstWhere((section) => section.labelKey == key)
        .output
        .copy!;
    expect(
      hex(opened, 'colors.space_hex'),
      hex(output, 'randomizer_color.hex'),
    );
  });
}
