/// EIA-96-Codes auf SMD-Widerständen: das Tool.
library;

import '../../../domain/resistor/resistor.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _exponents = {
  'z': -3,
  'y': -2,
  'x': -1,
  'a': 0,
  'b': 1,
  'c': 2,
  'd': 3,
  'e': 4,
  'f': 5,
};

final class ResistorEia96Tool extends CalcTool<ResistorEia96Model> {
  const ResistorEia96Tool();

  @override
  ToolDefinition get definition => resistorEia96Definition;

  @override
  ResistorEia96Model create(FieldValues values) =>
      (code: values.integer('code'), multiplier: values.choice('multiplier'));

  @override
  Result<ToolOutput> run(ResistorEia96Model model, RunContext ctx) {
    final value = displayNumber(
      scaled(eia96Value(model.code), _exponents[model.multiplier]!),
    );
    return Ok(TextOutput(value, display: '$value Ω'));
  }
}

ToolEntry createEntry() => const ToolEntry(ResistorEia96Tool());
