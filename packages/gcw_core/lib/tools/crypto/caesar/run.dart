/// Caesar-Chiffre: das Tool. Die Logik teilt es sich mit den ROT-Tools.
library;

import '../../../domain/rotation/rotation.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CaesarTool extends CodecTool<CaesarModel> {
  const CaesarTool();

  @override
  ToolDefinition get definition => caesarDefinition;

  @override
  CaesarModel create(FieldValues values) =>
      CaesarModel(values.text('input'), values.integer('key'));

  @override
  Result<ToolOutput> encode(CaesarModel model, RunContext ctx) =>
      Ok(TextOutput(rotateText(model.input, model.key)));

  @override
  Result<ToolOutput> decode(CaesarModel model, RunContext ctx) =>
      Ok(TextOutput(rotateText(model.input, -model.key)));
}

ToolEntry createEntry() => const ToolEntry(CaesarTool());
