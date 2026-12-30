/// Bifid-Chiffre: Quadrat mit Transposition: das Tool.
library;

import '../../../domain/letter_square/bifid.dart';
import '../../../domain/letter_square/letter_square.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BifidTool extends CodecTool<BifidModel> {
  const BifidTool();

  @override
  ToolDefinition get definition => bifidDefinition;

  @override
  BifidModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    order: values.choice('order'),
    size: int.parse(values.choice('size')),
    merge: values.choice('merge'),
  );

  @override
  Result<ToolOutput> encode(BifidModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(BifidModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(BifidModel model, {required bool decrypt}) {
    final square = LetterSquare(
      size: model.size,
      key: model.key,
      order: model.order,
      merge: model.merge,
    );
    final text = bifid(model.input, square, decrypt: decrypt);
    final labels = '123456'.substring(0, model.size);
    return Ok(squareResult(text, square.grid(labels, labels)));
  }
}

ToolEntry createEntry() => const ToolEntry(BifidTool());
