/// Fox-Code: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class FoxTool extends CodecTool<FoxModel> {
  const FoxTool();

  @override
  ToolDefinition get definition => foxDefinition;

  @override
  FoxModel create(FieldValues values) => FoxModel(values.text('input'));

  @override
  Result<ToolOutput> encode(FoxModel model, RunContext ctx) =>
      Ok(TextOutput(encodeFox(model.input)));

  @override
  Result<ToolOutput> decode(FoxModel model, RunContext ctx) =>
      Ok(TextOutput(decodeFox(model.input)));
}

ToolEntry createEntry() => const ToolEntry(FoxTool());
