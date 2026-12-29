/// Nadeltelegraphen: das Tool, ein Lauf für alle Mitglieder.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class GaussWeberTelegraphTool
    extends CodecTool<GaussWeberTelegraphModel> {
  const GaussWeberTelegraphTool();

  @override
  ToolDefinition get definition => gaussWeberTelegraphDefinition;

  @override
  GaussWeberTelegraphModel create(FieldValues values) =>
      GaussWeberTelegraphModel(
        member: values.member,
        input: values.text('input'),
      );

  @override
  Result<ToolOutput> encode(GaussWeberTelegraphModel model, RunContext ctx) =>
      Ok(TextOutput(encodeTelegraph(model.input, model.member)));

  @override
  Result<ToolOutput> decode(GaussWeberTelegraphModel model, RunContext ctx) =>
      Ok(TextOutput(decodeTelegraph(model.input, model.member)));
}

ToolEntry createEntry() => const ToolEntry(GaussWeberTelegraphTool());
