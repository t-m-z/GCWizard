/// Schrift aus dem Film „Predator“: das Tool.
library;

import '../../../domain/optical_telegraphs/display_code.dart';
import '../../../domain/segment_display/display_output.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/predator_signs.dart';
import 'model.dart';

final class PredatorTool extends CodecTool<PredatorModel>
    implements HasDisplayInput {
  const PredatorTool();

  @override
  ToolDefinition get definition => predatorDefinition;

  @override
  PredatorModel create(FieldValues values) =>
      values.text(values.mode == 'encode' ? 'input' : 'segments');

  @override
  DisplayInput displayInput(Map<String, Object?> values) => predatorInput;

  @override
  Result<ToolOutput> encode(PredatorModel model, RunContext ctx) {
    final displays = [
      for (final char in model.split('')) ?predatorCode.segmentsOf(char),
    ];
    return Ok(
      displayOutput(
        displays,
        scene: predatorScene,
        name: definition.id,
        codes: predatorInput.write(displays),
      ),
    );
  }

  @override
  Result<ToolOutput> decode(
    PredatorModel model,
    RunContext ctx,
  ) => readDisplays(predatorInput, model).map((displays) {
    final also = <String, String>{};
    final text = StringBuffer();
    for (final display in displays) {
      final chars = predatorCode.textsOf(display);
      text.write(chars.lastOrNull ?? unknownDisplay);
      if (chars.length > 1) {
        also[predatorInput.writeDisplay(display)] = chars.reversed.join(', ');
      }
    }
    return displayOutput(
      displays,
      scene: predatorScene,
      name: definition.id,
      text: '$text',
      also: [for (final MapEntry(:key, :value) in also.entries) (key, value)],
    );
  });
}

ToolEntry createEntry() => const ToolEntry(PredatorTool());
