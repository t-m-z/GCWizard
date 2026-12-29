/// Räubersprache: das Tool.
library;

import '../../../domain/language_games/doubled_letters.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final _consonants = 'bcdfghjklmnpqrstvwxyz'.split('');

final class RobberLanguageTool extends CodecTool<RobberLanguageModel> {
  const RobberLanguageTool();

  @override
  ToolDefinition get definition => robberLanguageDefinition;

  @override
  RobberLanguageModel create(FieldValues values) =>
      (input: values.text('input'));

  @override
  Result<ToolOutput> encode(RobberLanguageModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(RobberLanguageModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    RobberLanguageModel model, {
    required bool decrypt,
  }) => Ok(
    TextOutput(
      (decrypt ? undoubleSounds : doubleSounds)(
        model.input,
        _consonants,
        (sound) => '${sound}o$sound',
      ),
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(RobberLanguageTool());
