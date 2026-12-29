/// Hühnersprache: das Tool.
library;

import '../../../domain/language_games/doubled_letters.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ChickenLanguageTool extends CodecTool<ChickenLanguageModel> {
  const ChickenLanguageTool();

  @override
  ToolDefinition get definition => chickenLanguageDefinition;

  @override
  ChickenLanguageModel create(FieldValues values) =>
      (input: values.text('input'));

  @override
  Result<ToolOutput> encode(ChickenLanguageModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(ChickenLanguageModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    ChickenLanguageModel model, {
    required bool decrypt,
  }) => Ok(
    TextOutput(
      (decrypt ? undoubleSounds : doubleSounds)(
        model.input,
        vowelSounds,
        (sound) => '${sound}h${sound}def$sound',
      ),
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(ChickenLanguageTool());
