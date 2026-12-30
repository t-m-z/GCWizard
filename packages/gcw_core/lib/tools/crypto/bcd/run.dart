/// BCD-Codes: das Tool, ein Lauf für alle Mitglieder.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../../../domain/bcd/bcd.dart';
import 'definition.dart';
import 'model.dart';

final class BcdTool extends CodecTool<BcdModel> {
  const BcdTool();

  @override
  ToolDefinition get definition => bcdDefinition;

  @override
  BcdModel create(FieldValues values) =>
      BcdModel(member: values.member, input: values.text('input'));

  @override
  Result<ToolOutput> encode(BcdModel model, RunContext ctx) =>
      Ok(TextOutput(encodeBcd(model.input, model.member)));

  @override
  Result<ToolOutput> decode(BcdModel model, RunContext ctx) =>
      Ok(TextOutput(decodeBcd(model.input, model.member)));
}

ToolEntry createEntry() => const ToolEntry(BcdTool());
