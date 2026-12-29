/// Bacon-Chiffre: Buchstaben als Gruppen aus A und B: das Tool.
library;

import '../../../domain/bacon/bacon.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BaconTool extends CodecTool<BaconModel> {
  const BaconTool();

  @override
  ToolDefinition get definition => baconDefinition;

  @override
  BaconModel create(FieldValues values) => (
    input: values.text('input'),
    full: values.choice('alphabet') == 'full',
    binary: values.choice('signs') == '01',
    swapped: values.flag('swapped'),
  );

  @override
  Result<ToolOutput> encode(BaconModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(BaconModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(BaconModel model, {required bool decrypt}) {
    if (!decrypt) {
      var code = encodeBacon(model.input, full: model.full);
      if (model.swapped) code = swapBacon(code);
      return Ok(TextOutput(model.binary ? baconToBinary(code) : code));
    }
    var code = model.binary
        ? baconFromBinary(model.input)
        : model.input.toUpperCase();
    if (model.swapped) code = swapBacon(code);
    return Ok(TextOutput(decodeBacon(code, full: model.full)));
  }
}

ToolEntry createEntry() => const ToolEntry(BaconTool());
