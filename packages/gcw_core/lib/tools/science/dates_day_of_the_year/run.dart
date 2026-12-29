/// Der wievielte Tag im Jahr: das Tool.
library;

import '../../../domain/dates/dates.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DatesDayOfTheYearTool extends CodecTool<DatesDayOfTheYearModel> {
  const DatesDayOfTheYearTool();

  @override
  ToolDefinition get definition => datesDayOfTheYearDefinition;

  @override
  DatesDayOfTheYearModel create(FieldValues values) => (
    date: values.mode == 'encode'
        ? values.dateTime('date')
        // Tag 0 und Tage nach dem Jahresende zählen weiter.
        : DateTime.utc(values.integer('year'), 1, values.integer('day')),
  );

  @override
  Result<ToolOutput> encode(DatesDayOfTheYearModel model, RunContext ctx) =>
      Ok(_output(model.date, NumberOutput(dayOfYear(model.date))));

  @override
  Result<ToolOutput> decode(DatesDayOfTheYearModel model, RunContext ctx) =>
      Ok(_output(model.date, TextOutput(formatDate(model.date))));

  static ToolOutput _output(DateTime date, ToolOutput first) => SectionsOutput([
    (
      labelKey: first is NumberOutput
          ? 'dates_day_of_the_year.day'
          : 'dates.date',
      output: first,
    ),
    (
      labelKey: 'dates.weekday',
      output: TableOutput(
        const ['dates.weekday'],
        [
          [weekdayKey(date)],
        ],
        translatedColumns: const {0},
      ),
    ),
    (
      labelKey: 'dates_day_of_the_year.numbers',
      output: TableOutput(
        const [
          'dates_day_of_the_year.system',
          'dates_day_of_the_year.weekday_number',
          'dates_day_of_the_year.week',
        ],
        [
          [
            'dates_day_of_the_year.iso',
            '${date.weekday}',
            '${WeekSystem.iso.weekOf(date).week}',
          ],
          [
            'dates_day_of_the_year.sunday',
            '${date.weekday % 7 + 1}',
            '${weekFromJanuaryFirst(date)}',
          ],
        ],
        translatedColumns: const {0},
        sortTranslated: false,
      ),
    ),
  ]);
}

ToolEntry createEntry() => const ToolEntry(DatesDayOfTheYearTool());
