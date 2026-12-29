/// Lüneburger Rechentisch: das Tool.
library;

import '../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/coin_table.dart';
import 'model.dart';

final class LueneburgCalculationTableTool
    extends CalcTool<LueneburgCalculationTableModel>
    implements HasDisplayInput {
  const LueneburgCalculationTableTool();

  @override
  ToolDefinition get definition => lueneburgCalculationTableDefinition;

  @override
  LueneburgCalculationTableModel create(FieldValues values) =>
      (calculation: values.text('calculation'));

  @override
  DisplayInput displayInput(Map<String, Object?> values) => coinInput;

  @override
  Result<ToolOutput> run(LueneburgCalculationTableModel model, RunContext ctx) {
    final calculation = readCalculation(model.calculation);
    if (calculation == null) {
      return const Err(
        AppException(
          'error_lueneburg_calculation_table_input',
          fields: {'field': 'calculation'},
        ),
      );
    }
    final (:left, :right, :minus) = calculation;
    if (minus && left < right) {
      return const Err(
        AppException(
          'error_lueneburg_calculation_table_negative',
          fields: {'field': 'calculation'},
        ),
      );
    }
    final steps = coinSteps(left, right, minus: minus);
    String roman(List<int> coins) {
      final text = coinsRoman(coins);
      return text.isEmpty ? '–' : text;
    }

    final result = steps.last.left;
    return Ok(
      SectionsOutput([
        (labelKey: 'result', output: TextOutput('${coinsValue(result)}')),
        (
          labelKey: 'lueneburg_calculation_table.roman',
          output: TextOutput(roman(result)),
        ),
        (
          labelKey: 'lueneburg_calculation_table.steps',
          output: SceneOutput(
            [
              // Je vier Schritte in einem Bild, sonst wären sie zu klein.
              for (var i = 0; i < steps.length; i += 4)
                tiledScene(
                  [
                    for (final step in steps.skip(i).take(4))
                      coinScene(step, minus: minus),
                  ],
                  columns: 2,
                  gap: 1.5,
                  lineGap: 1,
                ),
            ],
            name: 'lueneburg_calculation_table',
            display: '',
            large: true,
          ),
        ),
        (
          labelKey: 'lueneburg_calculation_table.step_list',
          output: TableOutput(
            const [
              'lueneburg_calculation_table.step',
              'lueneburg_calculation_table.left',
              'lueneburg_calculation_table.right',
            ],
            [
              for (final (i, step) in steps.indexed)
                ['$i', roman(step.left), roman(step.right)],
            ],
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(LueneburgCalculationTableTool());
