/// Ave-Maria-Code: das Tool.
library;

import '../../../domain/ciphers/ave_maria.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AveMariaTool extends CodecTool<AveMariaModel> {
  const AveMariaTool();

  @override
  ToolDefinition get definition => aveMariaDefinition;

  @override
  AveMariaModel create(FieldValues values) =>
      AveMariaModel(values.text('input'));

  @override
  Result<ToolOutput> encode(AveMariaModel model, RunContext ctx) =>
      Ok(TextOutput(encodeAveMaria(model.input)));

  @override
  Result<ToolOutput> decode(AveMariaModel model, RunContext ctx) =>
      Ok(TextOutput(decodeAveMaria(model.input)));
}

ToolEntry createEntry() => const ToolEntry(AveMariaTool());
