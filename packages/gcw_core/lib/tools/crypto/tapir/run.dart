/// Tapir, Codetafel der DDR: das Tool.
library;

import '../../../domain/ddr_codes/ddr_code.dart';
import '../../../domain/ddr_codes/tapir.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TapirTool extends CodecTool<TapirModel> {
  const TapirTool();

  @override
  ToolDefinition get definition => tapirDefinition;

  @override
  TapirModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(TapirModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(TapirModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(TapirModel model, {required bool decrypt}) {
    final convert = decrypt ? ddrDecrypt : ddrEncrypt;
    return Ok(TextOutput(convert(model.input, tapirCode, model.key)));
  }
}

ToolEntry createEntry() => const ToolEntry(TapirTool());
