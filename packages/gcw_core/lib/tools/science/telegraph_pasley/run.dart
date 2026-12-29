/// Telegraf von Charles William Pasley mit zwei Armen (1807): das Tool.
library;

import '../../../domain/optical_telegraphs/shifted_codes.dart';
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
  id: 'telegraph_pasley',
  input: pasleyInput,
  scene: pasleyScene,
);

final class PasleyTelegraphTool extends CodecTool<PasleyModel>
    implements HasDisplayInput {
  const PasleyTelegraphTool();

  @override
  ToolDefinition get definition => pasleyTelegraphDefinition;

  @override
  PasleyModel create(FieldValues values) => telegraphInput(values);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => pasleyInput;

  @override
  Result<ToolOutput> encode(PasleyModel model, RunContext ctx) =>
      Ok(telegraphSigns(_telegraph, encodePasley(model)));

  @override
  Result<ToolOutput> decode(PasleyModel model, RunContext ctx) =>
      telegraphText(_telegraph, model, decodePasley);
}

ToolEntry createEntry() => const ToolEntry(PasleyTelegraphTool());
