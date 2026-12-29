/// Winkeralphabet: Signale mit zwei Flaggen: das Tool.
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
  id: 'semaphore_telegraph',
  input: semaphoreInput,
  scene: semaphoreScene,
);

final class SemaphoreTelegraphTool extends CodecTool<SemaphoreModel>
    implements HasDisplayInput {
  const SemaphoreTelegraphTool();

  @override
  ToolDefinition get definition => semaphoreTelegraphDefinition;

  @override
  SemaphoreModel create(FieldValues values) => telegraphInput(values);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => semaphoreInput;

  @override
  Result<ToolOutput> encode(SemaphoreModel model, RunContext ctx) =>
      Ok(telegraphSigns(_telegraph, encodeSemaphore(model)));

  @override
  Result<ToolOutput> decode(SemaphoreModel model, RunContext ctx) =>
      telegraphText(_telegraph, model, decodeSemaphore);
}

ToolEntry createEntry() => const ToolEntry(SemaphoreTelegraphTool());
