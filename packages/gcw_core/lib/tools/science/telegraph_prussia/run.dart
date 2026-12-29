/// Preußischer optischer Telegraf (1832): das Tool.
library;

import '../../../domain/optical_telegraphs/prussia.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/telegraph.dart';
import 'definition.dart';
import 'model.dart';

final Telegraph _telegraph = (
  id: 'telegraph_prussia',
  input: prussiaInput,
  scene: prussiaScene,
);

final class PrussiaTelegraphTool extends CodecTool<PrussiaModel>
    implements HasDisplayInput {
  const PrussiaTelegraphTool();

  @override
  ToolDefinition get definition => prussiaTelegraphDefinition;

  @override
  PrussiaModel create(FieldValues values) => telegraphInput(values);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => prussiaInput;

  @override
  Result<ToolOutput> encode(PrussiaModel model, RunContext ctx) =>
      Ok(telegraphCodes(_telegraph, encodePrussia(model)));

  @override
  Result<ToolOutput> decode(PrussiaModel model, RunContext ctx) =>
      telegraphMeanings(_telegraph, model, (code) => [prussiaText(code)]);
}

ToolEntry createEntry() => const ToolEntry(PrussiaTelegraphTool());
