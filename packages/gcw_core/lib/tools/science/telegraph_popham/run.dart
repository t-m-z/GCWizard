/// Telegraf von Home Riggs Popham mit zwei Armen (1816): das Tool.
library;

import '../../../domain/optical_telegraphs/codes.dart';
import '../../../domain/optical_telegraphs/scenes.dart';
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
  id: 'telegraph_popham',
  input: pophamInput,
  scene: pophamScene,
);

final class PophamTelegraphTool extends CodecTool<PophamModel>
    implements HasDisplayInput {
  const PophamTelegraphTool();

  @override
  ToolDefinition get definition => pophamTelegraphDefinition;

  @override
  PophamModel create(FieldValues values) => telegraphInput(values);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => pophamInput;

  @override
  Result<ToolOutput> encode(PophamModel model, RunContext ctx) =>
      Ok(telegraphSigns(_telegraph, pophamCode.encode(model)));

  @override
  Result<ToolOutput> decode(PophamModel model, RunContext ctx) => telegraphText(
    _telegraph,
    model,
    (displays) => readWith(pophamCode, displays),
  );
}

ToolEntry createEntry() => const ToolEntry(PophamTelegraphTool());
