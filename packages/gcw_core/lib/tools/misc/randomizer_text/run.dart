/// Text mischen: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerTextTool extends CalcTool<RandomizerTextModel> {
  const RandomizerTextTool();

  @override
  ToolDefinition get definition => randomizerTextDefinition;

  @override
  RandomizerTextModel create(FieldValues values) => (
    text: values.text('text'),
    lines: values.choice('scope') == 'lines',
    removeSpaces: values.flag('remove_spaces'),
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerTextModel model, RunContext ctx) {
    final random = SeededRandom(model.seed);
    if (model.lines) {
      return Ok(
        TextOutput(
          random.shuffle(model.text.split(RegExp(r'\r?\n'))).join('\n'),
        ),
      );
    }
    final text = model.removeSpaces
        ? model.text.replaceAll(RegExp(r'\s'), '')
        : model.text;
    // Ganze Zeichen, damit Emojis nicht zerfallen.
    return Ok(
      TextOutput(String.fromCharCodes(random.shuffle(text.runes.toList()))),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerTextTool());
