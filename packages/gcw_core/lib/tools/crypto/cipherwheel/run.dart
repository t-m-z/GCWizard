/// Chiffrierscheibe: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class CipherWheelTool extends CodecTool<CipherWheelModel> {
  const CipherWheelTool();

  @override
  ToolDefinition get definition => cipherWheelDefinition;

  @override
  CipherWheelModel create(FieldValues values) => CipherWheelModel(
    values.text('input'),
    letter: values.text('letter').trim().toUpperCase(),
    value: values.integer('value'),
  );

  @override
  Result<ToolOutput> encode(CipherWheelModel model, RunContext ctx) =>
      _run(model, (key) => encodeCipherWheel(model.input, key).join(' '));

  @override
  Result<ToolOutput> decode(CipherWheelModel model, RunContext ctx) =>
      _run(model, (key) => decodeCipherWheel(model.input, key));

  static Result<ToolOutput> _run(
    CipherWheelModel model,
    String Function(int key) translate,
  ) {
    if (!RegExp(r'^[A-Z]$').hasMatch(model.letter)) {
      return const Err(
        AppException('error_cipherwheel_letter', fields: {'field': 'letter'}),
      );
    }
    return Ok(TextOutput(translate(cipherWheelKey(model.letter, model.value))));
  }
}

ToolEntry createEntry() => const ToolEntry(CipherWheelTool());
