/// Gelbe Punkte von Farblaserdruckern: das Tool.
library;

import '../../../domain/segment_display/display_output.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/tracking_dots.dart';
import 'model.dart';

final class MachineIdentificationCodeTool
    extends CalcTool<MachineIdentificationCodeModel>
    implements HasDisplayInput {
  const MachineIdentificationCodeTool();

  @override
  ToolDefinition get definition => machineIdentificationCodeDefinition;

  @override
  MachineIdentificationCodeModel create(FieldValues values) =>
      (dots: values.text('dots'));

  @override
  DisplayInput displayInput(Map<String, Object?> values) => dotsInput;

  @override
  Result<ToolOutput> run(
    MachineIdentificationCodeModel model,
    RunContext ctx,
  ) => readDisplays(dotsInput, model.dots, field: 'dots').flatMap((codes) {
    if (codes.length != 1) {
      return const Err(
        AppException(
          'error_machine_identification_code_single',
          fields: {'field': 'dots'},
        ),
      );
    }
    final dots = codes.single;
    final (:columns, :rows) = parityErrors(dots);
    final intact = columns.isEmpty && rows.isEmpty;
    return Ok(
      SectionsOutput([
        if (intact) ...[
          (
            labelKey: 'machine_identification_code.time',
            output: TextOutput(dotsTime(dots)),
          ),
          (
            labelKey: 'machine_identification_code.serial',
            output: TextOutput(dotsSerial(dots)),
          ),
        ],
        if (columns.isNotEmpty)
          (
            labelKey: 'machine_identification_code.wrong_columns',
            output: TextOutput(columns.join(', ')),
          ),
        if (rows.isNotEmpty)
          (
            labelKey: 'machine_identification_code.wrong_rows',
            output: TextOutput(rows.join(', ')),
          ),
        (
          labelKey: 'machine_identification_code.columns',
          output: TableOutput(
            const [
              'machine_identification_code.column',
              'machine_identification_code.meaning',
              'machine_identification_code.value',
            ],
            [
              for (final (i, meaning) in dotColumns.indexed)
                [
                  '${i + 1}',
                  meaning,
                  '${columnBits(dots, i + 1)} = ${columnValue(dots, i + 1)}',
                ],
            ],
            translatedColumns: const {1},
            sortTranslated: false,
          ),
        ),
      ]),
    );
  });
}

ToolEntry createEntry() => const ToolEntry(MachineIdentificationCodeTool());
