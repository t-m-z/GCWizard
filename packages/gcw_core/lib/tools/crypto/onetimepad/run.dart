/// One-Time-Pad: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class OneTimePadTool extends CodecTool<OneTimePadModel> {
  const OneTimePadTool();

  @override
  ToolDefinition get definition => oneTimePadDefinition;

  @override
  OneTimePadModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    firstValue: values.integer('first_value'),
  );

  @override
  Result<ToolOutput> encode(OneTimePadModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(OneTimePadModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    OneTimePadModel model, {
    required bool decrypt,
  }) =>
      vigenereText(
        toUpperCaseWithSZ(model.input),
        model.key,
        variant: VigenereVariant.once,
        firstValue: model.firstValue,
        decrypt: decrypt,
      ).map(
        (text) => TextOutput(
          text,
          noticeKey: vigenereKeyTooShort(model.input, model.key)
              ? 'crypto.key_too_short'
              : null,
        ),
      );
}

ToolEntry createEntry() => const ToolEntry(OneTimePadTool());
