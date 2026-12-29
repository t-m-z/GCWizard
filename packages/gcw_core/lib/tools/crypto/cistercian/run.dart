/// Zahlen der Zisterzienser: das Tool.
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
import 'logic/cistercian_signs.dart';
import 'model.dart';

const _max = 9999;

final class CistercianTool extends CodecTool<CistercianModel>
    implements HasDisplayInput {
  const CistercianTool();

  @override
  ToolDefinition get definition => cistercianDefinition;

  @override
  CistercianModel create(FieldValues values) =>
      values.text(values.mode == 'encode' ? 'input' : 'segments');

  @override
  DisplayInput displayInput(Map<String, Object?> values) => cistercianInput;

  @override
  Result<ToolOutput> encode(CistercianModel model, RunContext ctx) {
    final displays = <Set<String>>[];
    for (final match in RegExp(r'\d+').allMatches(model)) {
      final number = BigInt.parse(match[0]!);
      if (number > BigInt.from(_max)) {
        return Err(
          AppException(
            'error_cistercian_max',
            fields: {'field': 'input', 'number': match[0]!, 'max': _max},
          ),
        );
      }
      displays.add(cistercianSign(number.toInt()));
    }
    return Ok(
      displayOutput(
        displays,
        scene: cistercianScene,
        name: definition.id,
        codes: cistercianInput.write(displays),
      ),
    );
  }

  @override
  Result<ToolOutput> decode(CistercianModel model, RunContext ctx) =>
      readDisplays(cistercianInput, model).map(
        (displays) => displayOutput(
          displays,
          scene: cistercianScene,
          name: definition.id,
          text: [
            for (final display in displays)
              cistercianNumber(display) ?? unknownDisplay,
          ].join(' '),
        ),
      );
}

ToolEntry createEntry() => const ToolEntry(CistercianTool());
