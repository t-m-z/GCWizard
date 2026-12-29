/// Klappentelegraf von Ole Ohlsen (Norwegen, 1808): das Tool.
library;

import '../../../domain/optical_telegraphs/ohlsen.dart';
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
  id: 'telegraph_ohlsen',
  input: ohlsenInput,
  scene: ohlsenInput.scene,
);

final class OhlsenTelegraphTool extends CodecTool<OhlsenModel>
    implements HasDisplayInput {
  const OhlsenTelegraphTool();

  @override
  ToolDefinition get definition => ohlsenTelegraphDefinition;

  @override
  OhlsenModel create(FieldValues values) => telegraphInput(values);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => ohlsenInput;

  @override
  Result<ToolOutput> encode(OhlsenModel model, RunContext ctx) =>
      Ok(telegraphCodes(_telegraph, ohlsenCodes.encode(model, phrases: true)));

  @override
  Result<ToolOutput> decode(OhlsenModel model, RunContext ctx) =>
      telegraphMeanings(
        _telegraph,
        model,
        ohlsenCodes.textsOf,
        separator: '\n',
      );
}

ToolEntry createEntry() => const ToolEntry(OhlsenTelegraphTool());
