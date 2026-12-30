/// Trifid-Chiffre: drei Quadrate mit je 3x3 Feldern: das Tool.
library;

import '../../../domain/letter_square/trifid.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TrifidTool extends CodecTool<TrifidModel> {
  const TrifidTool();

  @override
  ToolDefinition get definition => trifidDefinition;

  @override
  TrifidModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    order: values.choice('order'),
    block: values.integer('block'),
  );

  @override
  Result<ToolOutput> encode(TrifidModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(TrifidModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(TrifidModel model, {required bool decrypt}) {
    final letters = trifidLetters(model.key, reverse: model.order == 'za');
    if (letters == null) {
      return const Err(
        AppException('error_trifid_key', fields: {'field': 'key'}),
      );
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'square.text',
          output: TextOutput(
            trifid(model.input, letters, model.block, decrypt: decrypt),
          ),
        ),
        (labelKey: 'trifid.grid', output: TextOutput(trifidGrid(letters))),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TrifidTool());
