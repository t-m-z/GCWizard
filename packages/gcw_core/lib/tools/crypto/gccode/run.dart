/// GC-Code: Kennung eines Geocaches und interne Nummer: das Tool.
library;

import '../../../domain/gc_codes/gc_code.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class GCCodeTool extends CodecTool<GCCodeModel> {
  const GCCodeTool();

  @override
  ToolDefinition get definition => gCCodeDefinition;

  @override
  GCCodeModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(GCCodeModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(GCCodeModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(GCCodeModel model, {required bool decrypt}) =>
      (decrypt ? idOfGCCode(model.input) : gcCodeOfId(model.input)).map(
        TextOutput.new,
      );
}

ToolEntry createEntry() => const ToolEntry(GCCodeTool());
