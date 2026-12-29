/// Vigenère-Chiffre: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'alphabets.dart';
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
    letters:
        vigenereAlphabets[values.choice('alphabet')] ??
        toUpperCaseWithSZ(values.text('custom_alphabet'))
            .split('')
            .toSet()
            .join(),
  );

  @override
  Result<ToolOutput> encode(VigenereModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(VigenereModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(VigenereModel model, {required bool decrypt}) {
    if (model.letters.isEmpty) {
      return const Err(
        AppException(
          'error_field_missing',
          fields: {'field': 'custom_alphabet'},
        ),
      );
    }
    // Ohne Schlüssel bleibt der Text, wie er ist.
    if (model.key.trim().isEmpty) return Ok(TextOutput(model.input));
    final shifts = vigenereShifts(
      model.key,
      model.letters,
      firstValue: model.firstValue,
    );
    if (shifts.isEmpty) {
      return const Err(
        AppException('error_vigenere_key', fields: {'field': 'key'}),
      );
    }
    return Ok(
      TextOutput(
        vigenere(
          model.input,
          shifts,
          letters: model.letters,
          variant: model.variant,
          firstValue: model.firstValue,
          decrypt: decrypt,
        ),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(VigenereTool());
