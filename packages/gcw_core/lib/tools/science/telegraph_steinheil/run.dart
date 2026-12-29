/// Schreibtelegraf von Carl August von Steinheil (1837): das Tool.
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
  id: 'telegraph_steinheil',
  input: steinheilInput,
  scene: steinheilScene,
);

final class SteinheilTelegraphTool extends CodecTool<SteinheilModel>
    implements HasDisplayInput {
  const SteinheilTelegraphTool();

  @override
  ToolDefinition get definition => steinheilTelegraphDefinition;

  @override
  SteinheilModel create(FieldValues values) => telegraphInput(values);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => steinheilInput;

  @override
  Result<ToolOutput> encode(SteinheilModel model, RunContext ctx) =>
      Ok(telegraphSigns(_telegraph, steinheilCode.encode(model, words: true)));

  @override
  Result<ToolOutput> decode(SteinheilModel model, RunContext ctx) =>
      telegraphText(
        _telegraph,
        model,
        (displays) => readWith(steinheilCode, displays),
        also: steinheilCode,
      );
}

ToolEntry createEntry() => const ToolEntry(SteinheilTelegraphTool());
