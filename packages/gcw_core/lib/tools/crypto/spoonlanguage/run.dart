/// Löffelsprache: das Tool.
library;

import '../../../domain/language_games/doubled_letters.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class SpoonLanguageTool extends CodecTool<SpoonLanguageModel> {
  const SpoonLanguageTool();

  @override
  ToolDefinition get definition => spoonLanguageDefinition;

  @override
  SpoonLanguageModel create(FieldValues values) =>
      (input: values.text('input'));

  @override
  Result<ToolOutput> encode(SpoonLanguageModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(SpoonLanguageModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    SpoonLanguageModel model, {
    required bool decrypt,
  }) => Ok(
    TextOutput(
      (decrypt ? undoubleSounds : doubleSounds)(
        model.input,
        vowelSounds,
        (sound) => '${sound}lew$sound',
      ),
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(SpoonLanguageTool());
