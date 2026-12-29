/// Nadeltelegraf von Alphonse Foy und Louis Breguet (Frankreich, 1840): das Tool.
library;

import '../../../domain/optical_telegraphs/chappe_codes.dart';
import '../../../domain/optical_telegraphs/chappe_scene.dart';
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
  id: 'telegraph_chappe_foybreguet',
  input: foyBreguetInput,
  scene: chappeScene,
);

final class FoyBreguetTelegraphTool extends CodecTool<FoyBreguetModel>
    implements HasDisplayInput {
  const FoyBreguetTelegraphTool();

  @override
  ToolDefinition get definition => foyBreguetTelegraphDefinition;

  @override
  FoyBreguetModel create(FieldValues values) => telegraphInput(values);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => foyBreguetInput;

  @override
  Result<ToolOutput> encode(FoyBreguetModel model, RunContext ctx) =>
      Ok(telegraphSigns(_telegraph, foyBreguetCode.encode(model)));

  @override
  Result<ToolOutput> decode(FoyBreguetModel model, RunContext ctx) =>
      telegraphText(
        _telegraph,
        model,
        (displays) => readWith(foyBreguetCode, displays),
        also: foyBreguetCode,
      );
}

ToolEntry createEntry() => const ToolEntry(FoyBreguetTelegraphTool());
