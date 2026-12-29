/// UIC-Wagennummer entschlüsseln: das Tool.
library;

import '../../../domain/uic/heating.dart';
import '../../../domain/uic/vehicle_number.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UicWagoncodeTool extends CalcTool<UicWagoncodeModel> {
  const UicWagoncodeTool();

  @override
  ToolDefinition get definition => uicWagoncodeDefinition;

  @override
  UicWagoncodeModel create(FieldValues values) =>
      (number: values.text('number'));

  @override
  Result<ToolOutput> run(UicWagoncodeModel model, RunContext ctx) {
    final number = model.number.replaceAll(RegExp('[^0-9]'), '');
    if (number.length != 12) {
      return const Err(
        AppException('error_uic_number', fields: {'field': 'number'}),
      );
    }
    final heating = '567'.contains(number[0])
        ? heatingSystems[number.substring(6, 8)]
        : null;
    return Ok(
      SectionsOutput([
        (
          labelKey: 'uic.vehicle',
          output: propertyTable(vehicleProperties(number)),
        ),
        if (heating != null)
          (
            labelKey: 'uic.passenger_heatingsystem',
            output: TableOutput(
              const ['uic.passenger_heatingsystem_tension', 'uic.note'],
              [
                for (final (value, note) in heating) [value, note],
              ],
              translatedColumns: const {0, 1},
              sortTranslated: false,
            ),
          ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(UicWagoncodeTool());
