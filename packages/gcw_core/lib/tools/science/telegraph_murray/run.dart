/// Klappentelegraf von George Murray (England, 1795): das Tool.
library;

import '../../../domain/optical_telegraphs/murray_codes.dart';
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
  id: 'telegraph_murray',
  input: murrayInput,
  scene: murrayScene,
);

final _codes = {
  'royal_navy': murrayRoyalNavy,
  'fischer_2003': murrayFischer2003,
  'fischer_2007': murrayFischer2007,
  'roucoux': murrayRoucoux,
  'toolbox_2': murrayToolbox2,
  'toolbox_3': murrayToolbox3,
};

final class MurrayTelegraphTool extends CodecTool<MurrayModel>
    implements HasDisplayInput {
  const MurrayTelegraphTool();

  @override
  ToolDefinition get definition => murrayTelegraphDefinition;

  @override
  MurrayModel create(FieldValues values) =>
      (input: telegraphInput(values), code: _codes[values.choice('code')]!);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => murrayInput;

  @override
  Result<ToolOutput> encode(MurrayModel model, RunContext ctx) =>
      Ok(telegraphSigns(_telegraph, model.code.encode(model.input)));

  @override
  Result<ToolOutput> decode(MurrayModel model, RunContext ctx) => telegraphText(
    _telegraph,
    model.input,
    (displays) => readWith(model.code, displays),
    also: model.code,
  );
}

ToolEntry createEntry() => const ToolEntry(MurrayTelegraphTool());
