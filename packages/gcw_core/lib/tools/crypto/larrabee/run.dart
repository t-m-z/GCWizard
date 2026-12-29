/// Larrabee-Chiffre, Vigenère mit Buchstaben für Ziffern: das Tool.
library;

import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'digits.dart';
import 'model.dart';

final class LarrabeeTool extends CodecTool<LarrabeeModel> {
  const LarrabeeTool();

  @override
  ToolDefinition get definition => larrabeeDefinition;

  @override
  LarrabeeModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(LarrabeeModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(LarrabeeModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    LarrabeeModel model, {
    required bool decrypt,
  }) => vigenereText(
    decrypt ? model.input : digitsToLetters(model.input),
    model.key,
    decrypt: decrypt,
  ).map((text) => TextOutput(decrypt ? lettersToDigits(text) : text));
}

ToolEntry createEntry() => const ToolEntry(LarrabeeTool());
