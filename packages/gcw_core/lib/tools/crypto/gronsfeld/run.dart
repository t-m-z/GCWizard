/// Gronsfeld-Chiffre, Vigenère mit Ziffern als Schlüssel: das Tool.
library;

import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class GronsfeldTool extends CodecTool<GronsfeldModel> {
  const GronsfeldTool();

  @override
  ToolDefinition get definition => gronsfeldDefinition;

  @override
  GronsfeldModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    autokey: values.choice('variant') == 'autokey',
    firstValue: values.integer('first_value'),
  );

  @override
  Result<ToolOutput> encode(GronsfeldModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(GronsfeldModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    GronsfeldModel model, {
    required bool decrypt,
  }) {
    if (model.key.trim().isEmpty) return Ok(TextOutput(model.input));
    // Jede Ziffer zählt einzeln, anders als die Zahlen bei Vigenère.
    final shifts = [
      for (final digit in RegExp(r'\d').allMatches(model.key))
        int.parse(digit[0]!) + model.firstValue,
    ];
    if (shifts.isEmpty) {
      return const Err(
        AppException('error_gronsfeld_key', fields: {'field': 'key'}),
      );
    }
    return Ok(
      TextOutput(
        vigenere(
          model.input,
          shifts,
          variant: model.autokey
              ? VigenereVariant.autokey
              : VigenereVariant.repeat,
          firstValue: model.firstValue,
          decrypt: decrypt,
        ),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(GronsfeldTool());
