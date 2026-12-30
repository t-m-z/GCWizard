/// Chronogramm: römische Zahlzeichen in einem Text: das Tool.
library;

import '../../../domain/roman_numbers/roman_numbers.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ChronogramTool extends CalcTool<ChronogramModel> {
  const ChronogramTool();

  @override
  ToolDefinition get definition => chronogramDefinition;

  @override
  ChronogramModel create(FieldValues values) => (
    input: values.text('input'),
    juToIv: values.flag('ju_to_iv'),
    yToIi: values.flag('y_to_ii'),
    wToVv: values.flag('w_to_vv'),
  );

  @override
  Result<ToolOutput> run(ChronogramModel model, RunContext ctx) {
    final values = {
      ...romanValues,
      if (model.juToIv) ...{'J': 1, 'U': 5},
      if (model.yToIi) 'Y': 2,
      if (model.wToVv) 'W': 10,
    };
    final letters = model.input
        .toUpperCase()
        .split('')
        .where(values.containsKey);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'chronogram.sum',
          output: NumberOutput(
            letters.fold(0, (sum, letter) => sum + values[letter]!),
          ),
        ),
        (labelKey: 'chronogram.letters', output: TextOutput(letters.join())),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(ChronogramTool());
