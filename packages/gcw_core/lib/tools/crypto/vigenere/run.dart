/// Vigenère-Chiffre: das Tool.
library;

import '../../../domain/alphabets/letters.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _variants = {
  'repeat': VigenereVariant.repeat,
  'repeat_all': VigenereVariant.repeatAll,
  'autokey': VigenereVariant.autokey,
};

final class VigenereTool extends CodecTool<VigenereModel> {
  const VigenereTool();

  @override
  ToolDefinition get definition => vigenereDefinition;

  @override
  VigenereModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    variant: _variants[values.choice('variant')]!,
    firstValue: values.integer('first_value'),
    alphabet: values.choice('alphabet'),
    customAlphabet: values.text('custom_alphabet'),
  );

  @override
  Result<ToolOutput> encode(VigenereModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(VigenereModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    VigenereModel model, {
    required bool decrypt,
  }) => lettersOf(model.alphabet, model.customAlphabet)
      .flatMap(
        (letters) => vigenereText(
          model.input,
          model.key,
          letters: letters,
          variant: model.variant,
          firstValue: model.firstValue,
          decrypt: decrypt,
        ),
      )
      .map(TextOutput.new);
}

ToolEntry createEntry() => const ToolEntry(VigenereTool());
