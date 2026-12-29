/// Kalenderumrechnung: das Tool.
library;

import '../../../domain/calendars/calendars.dart';
import '../../../domain/calendars/maya.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// 1. Januar 1900 ist Excel-Tag 1.
const _excelStart = 2415021;

/// 0 Uhr des 1. Januar 1970 als Julianisches Datum.
const _unixStart = 2440587.5;

final class DatesCalendarTool extends CalcTool<DatesCalendarModel> {
  const DatesCalendarTool();

  @override
  ToolDefinition get definition => datesCalendarDefinition;

  @override
  DatesCalendarModel create(FieldValues values) => (
    calendar: values.choice('calendar'),
    date: values.text('date'),
    correlation: MayaCorrelation.values.byName(values.choice('correlation')),
  );

  @override
  Result<ToolOutput> run(DatesCalendarModel model, RunContext ctx) {
    final julianDate = switch (model.calendar) {
      'julian_date' ||
      'modified_julian_date' ||
      'unix' ||
      'excel' => _fromNumber(model.calendar, model.date),
      _ => _fromDate(model.calendar, model.date),
    };
    return switch (julianDate) {
      Ok(:final value) when value < 0 || value >= 100000000 => const Err(
        AppException('error_calendar_range', fields: {'field': 'date'}),
      ),
      Ok(:final value) => Ok(_output(value, model.correlation)),
      Err(:final error) => Err(error),
    };
  }

  static Result<double> _fromDate(String calendar, String text) {
    int? day;
    if (calendar == 'potrzebie') {
      day = parsePotrzebie(text);
    } else {
      final system = CalendarSystem.values.byName(calendar);
      final date = parseCalendarDate(text, system.monthNames);
      if (date != null) day = system.dayOf(date);
    }
    return day == null
        ? const Err(
            AppException('error_calendar_date', fields: {'field': 'date'}),
          )
        : Ok(day - 0.5);
  }

  static Result<double> _fromNumber(String calendar, String text) {
    final trimmed = text.trim().replaceAll(',', '.');
    final value = RegExp(r'^-?\d{1,15}(\.\d+)?$').hasMatch(trimmed)
        ? double.parse(trimmed)
        : null;
    if (value == null) {
      return const Err(
        AppException('error_calendar_number', fields: {'field': 'date'}),
      );
    }
    if (calendar == 'excel') {
      if (value < 1 || value.floor() == 60) {
        return Err(
          AppException(
            value < 1 ? 'error_calendar_range' : 'error_calendar_excel_60',
            fields: const {'field': 'date'},
          ),
        );
      }
      // Excel kennt einen 29. Februar 1900, den es nicht gab.
      return Ok(value + _excelStart - 1.5 - (value > 60 ? 1 : 0));
    }
    return Ok(switch (calendar) {
      'unix' => value / 86400 + _unixStart,
      'modified_julian_date' => value + 2400000.5,
      _ => value,
    });
  }

  static ToolOutput _output(double julianDate, MayaCorrelation correlation) {
    final day = (julianDate + 0.5).floor();
    final maya = day - correlation.start;
    String calendar(CalendarSystem system) {
      final date = system.dateOf(day);
      return date == null ? 'dates_calendar.before' : system.format(date);
    }

    String mayan(String Function(int days) format) =>
        maya < 0 ? 'dates_calendar.before' : format(maya);
    final excel = day - _excelStart + 1;
    return SectionsOutput([
      (
        labelKey: 'dates_calendar.dates',
        output: TableOutput(
          const ['dates_calendar.calendar', 'dates.date'],
          [
            for (final system in CalendarSystem.values)
              ['dates_calendar.${system.name}', calendar(system)],
            ['dates_calendar.potrzebie', formatPotrzebie(day)],
          ],
          translatedColumns: const {0, 1},
          sortTranslated: false,
        ),
      ),
      (
        labelKey: 'dates_calendar.maya',
        output: TableOutput(
          const ['dates_calendar.count', 'dates.value'],
          [
            ['dates_calendar.long_count', mayan(mayaLongCount)],
            ['dates_calendar.haab', mayan(mayaHaab)],
            ['dates_calendar.tzolkin', mayan(mayaTzolkin)],
            ['dates_calendar.day_count', mayan((days) => '$days')],
          ],
          translatedColumns: const {0, 1},
          sortTranslated: false,
        ),
      ),
      (
        labelKey: 'dates_calendar.day_counts',
        output: TableOutput(
          const ['dates_calendar.count', 'dates.value'],
          [
            ['dates_calendar.julian_date', '$day'],
            [
              'dates_calendar.modified_julian_date',
              _decimal(julianDate - 2400000.5),
            ],
            [
              'dates_calendar.unix',
              '${((julianDate - _unixStart) * 86400).round()}',
            ],
            [
              'dates_calendar.excel',
              excel < 1
                  ? 'dates_calendar.before'
                  : '${excel < 60 ? excel : excel + 1}',
            ],
          ],
          translatedColumns: const {0, 1},
          sortTranslated: false,
        ),
      ),
      (
        labelKey: 'dates.weekday',
        output: TableOutput(
          const ['dates_calendar.calendar', 'dates.weekday'],
          [
            ['dates_calendar.gregorian', 'dates.weekday_${weekdayOf(day) + 1}'],
            ['dates_calendar.islamic', islamicWeekday(day)],
            ['dates_calendar.hebrew', hebrewWeekday(day)],
            ['dates_calendar.persian', persianWeekday(day)],
          ],
          translatedColumns: const {0, 1},
          sortTranslated: false,
        ),
      ),
    ]);
  }

  /// Ohne Nachkommanullen; mehr als sechs Stellen trägt ein `double` hier nicht.
  static String _decimal(double value) {
    final text = value.toStringAsFixed(6);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}

ToolEntry createEntry() => const ToolEntry(DatesCalendarTool());
