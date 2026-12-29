/// Text auf eine andere Tastaturbelegung umrechnen: das Tool.
library;

import '../../../domain/keyboards/layouts.dart' show convertKeyboard;
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class KeyboardLayoutTool extends CalcTool<KeyboardLayoutModel> {
  const KeyboardLayoutTool();

  @override
  ToolDefinition get definition => keyboardLayoutDefinition;

  @override
  KeyboardLayoutModel create(FieldValues values) => (
    input: values.text('input'),
    from: values.choice('from'),
    to: values.choice('to'),
  );

  @override
  Result<ToolOutput> run(KeyboardLayoutModel model, RunContext ctx) {
    final (:text, :missing) = convertKeyboard(
      model.input,
      model.from,
      model.to,
    );
    if (missing.isEmpty) return Ok(TextOutput(text));
    return Ok(
      SectionsOutput([
        (labelKey: 'keyboard_layout.converted', output: TextOutput(text)),
        (labelKey: 'keyboard_layout.missing', output: TextOutput(missing)),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(KeyboardLayoutTool());
