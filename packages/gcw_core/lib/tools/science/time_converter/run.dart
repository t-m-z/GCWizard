/// Zeitangaben umrechnen: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Sekunden je Einheit; die Namen sind zugleich die Felder.
const _units = {
  'weeks': 604800,
  'days': 86400,
  'hours': 3600,
  'minutes': 60,
  'seconds': 1,
};

final class TimeConverterTool extends CalcTool<TimeConverterModel> {
  const TimeConverterTool();

  @override
  ToolDefinition get definition => timeConverterDefinition;

  @override
  TimeConverterModel create(FieldValues values) => (
    seconds: _units.entries.fold(
      0,
      (sum, unit) => sum + values.decimal(unit.key) * unit.value,
    ),
  );

  @override
  Result<ToolOutput> run(TimeConverterModel model, RunContext ctx) => Ok(
    TableOutput(
      const ['dates.unit', 'dates.value'],
      [
        for (final MapEntry(key: unit, value: seconds) in _units.entries)
          ['dates.$unit', displayNumber(model.seconds / seconds)],
      ],
      translatedColumns: const {0},
      sortTranslated: false,
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(TimeConverterTool());
