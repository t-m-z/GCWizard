/// Kalenderwoche: das Tool.
library;

import '../../../domain/dates/dates.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DatesCalendarWeekTool extends CodecTool<DatesCalendarWeekModel> {
  const DatesCalendarWeekTool();

  @override
  ToolDefinition get definition => datesCalendarWeekDefinition;

  @override
  DatesCalendarWeekModel create(FieldValues values) => (
    date: values.mode == 'encode' ? values.dateTime('date') : null,
    year: values.mode == 'decode' ? values.integer('year') : 0,
    week: values.mode == 'decode' ? values.integer('week') : 0,
    system: WeekSystem.values.byName(values.choice('system')),
  );

  @override
  Result<ToolOutput> encode(DatesCalendarWeekModel model, RunContext ctx) {
    final (:year, :week) = model.system.weekOf(model.date!);
    return Ok(
      SectionsOutput([
        (labelKey: 'dates_calendarweek.week', output: NumberOutput(week)),
        (labelKey: 'dates_calendarweek.week_year', output: NumberOutput(year)),
      ]),
    );
  }

  @override
  Result<ToolOutput> decode(DatesCalendarWeekModel model, RunContext ctx) {
    final start = model.system.startOf(model.year, model.week);
    if (start == null) {
      return const Err(
        AppException('error_calendarweek', fields: {'field': 'week'}),
      );
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'dates_calendarweek.start',
          output: TextOutput(formatDate(start)),
        ),
        (
          labelKey: 'dates_calendarweek.end',
          output: TextOutput(formatDate(start.add(const Duration(days: 6)))),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(DatesCalendarWeekTool());
