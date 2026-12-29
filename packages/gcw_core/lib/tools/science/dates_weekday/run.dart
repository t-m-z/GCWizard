/// Wochentag eines Datums: das Tool.
library;

import '../../../domain/dates/dates.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DatesWeekdayTool extends CalcTool<DatesWeekdayModel> {
  const DatesWeekdayTool();

  @override
  ToolDefinition get definition => datesWeekdayDefinition;

  @override
  DatesWeekdayModel create(FieldValues values) =>
      (date: values.dateTime('date'));

  @override
  Result<ToolOutput> run(DatesWeekdayModel model, RunContext ctx) => Ok(
    TableOutput(
      const ['dates.weekday'],
      [
        [weekdayKey(model.date)],
      ],
      translatedColumns: const {0},
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(DatesWeekdayTool());
