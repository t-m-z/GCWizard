/// Trithemius-Chiffre, Vigenère mit dem Alphabet als Schlüssel: das Tool.
library;

import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TrithemiusTool extends CodecTool<TrithemiusModel> {
  const TrithemiusTool();

  @override
  ToolDefinition get definition => trithemiusDefinition;

  @override
  TrithemiusModel create(FieldValues values) =>
      (input: values.text('input'), firstValue: values.integer('first_value'));

  @override
  Result<ToolOutput> encode(TrithemiusModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(TrithemiusModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    TrithemiusModel model, {
    required bool decrypt,
  }) => vigenereText(
    model.input,
    latinLetters,
    firstValue: model.firstValue,
    decrypt: decrypt,
  ).map(TextOutput.new);
}

ToolEntry createEntry() => const ToolEntry(TrithemiusTool());
