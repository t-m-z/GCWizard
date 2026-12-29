/// Jägerzaun-Chiffre: Text im Zickzack über mehrere Latten: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';
import 'rails.dart';

final class RailFenceTool extends CodecTool<RailFenceModel> {
  const RailFenceTool();

  @override
  ToolDefinition get definition => railFenceDefinition;

  @override
  RailFenceModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.integer('key'),
    password: values.text('password'),
    offset: values.integer('offset'),
  );

  @override
  Result<ToolOutput> encode(RailFenceModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(RailFenceModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    RailFenceModel model, {
    required bool decrypt,
  }) {
    final order = railFenceOrder(
      model.input.length,
      rails: model.key,
      password: model.password,
      offset: model.offset,
    );
    if (!decrypt) {
      return Ok(TextOutput([for (final i in order) model.input[i]].join()));
    }
    final output = List.filled(order.length, '');
    for (final (i, target) in order.indexed) {
      output[target] = model.input[i];
    }
    return Ok(TextOutput(output.join()));
  }
}

ToolEntry createEntry() => const ToolEntry(RailFenceTool());
