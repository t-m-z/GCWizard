/// Maya-Kalender: das Tool.
library;

import '../../../domain/calendars/calendars.dart';
import '../../../domain/calendars/maya.dart';
import '../../../domain/segment_display/display_output.dart';
import '../../../domain/whole_numbers/whole_numbers.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/maya_signs.dart';
import '../_common/number_signs.dart';
import 'definition.dart';
import 'model.dart';

/// Bis zu diesem Julianischen Tag rechnet der Kalender.
const _lastDay = 99999999;

final class MayaCalendarTool extends CodecTool<MayaCalendarModel>
    implements HasDisplayInput {
  const MayaCalendarTool();

  @override
  ToolDefinition get definition => mayaCalendarDefinition;

  @override
  MayaCalendarModel create(FieldValues values) => (
    input: numberSignsInput(values),
    correlation: MayaCorrelation.values.byName(values.choice('correlation')),
  );

  @override
  DisplayInput displayInput(Map<String, Object?> values) => mayaSigns.input;

  @override
  Result<ToolOutput> encode(MayaCalendarModel model, RunContext ctx) =>
      wholeNumber(model.input, 'number', min: BigInt.zero).flatMap(
        (days) => days > BigInt.from(_lastDay)
            ? _range('number', model.correlation)
            : _output(days.toInt(), model.correlation, field: 'number'),
      );

  @override
  Result<ToolOutput> decode(
    MayaCalendarModel model,
    RunContext ctx,
  ) => readDisplays(mayaSigns.input, model.input).flatMap((displays) {
    if (displays.isEmpty) return const Ok(TextOutput(''));
    final digits = [for (final display in displays) mayaSigns.valueOf(display)];
    final days = mayaDaysOf(digits.skipWhile((digit) => digit == 0).toList());
    if (digits.length > 1 && digits[digits.length - 2] > 17) {
      return Err(
        AppException(
          'error_mayacalendar_uinal',
          fields: {'field': 'segments', 'value': digits[digits.length - 2]},
        ),
      );
    }
    return days == null
        ? _range('segments', model.correlation)
        : _output(days, model.correlation, field: 'segments', digits: digits);
  });

  Err<Never> _range(String field, MayaCorrelation correlation) => Err(
    AppException(
      'error_mayacalendar_range',
      fields: {'field': field, 'max': _lastDay - correlation.start},
    ),
  );

  Result<ToolOutput> _output(
    int days,
    MayaCorrelation correlation, {
    required String field,
    List<int>? digits,
  }) {
    final day = days + correlation.start;
    if (day > _lastDay) return _range(field, correlation);
    String date(CalendarSystem system) => system.format(system.dateOf(day)!);
    return Ok(
      signsOutput(
        definition.id,
        mayaSigns,
        digits ?? mayaLongCountDigits(days),
        more: [
          (
            labelKey: 'mayacalendar.dates',
            output: TableOutput(
              const ['mayacalendar.count', 'mayacalendar.value'],
              [
                ['mayacalendar.days', '$days'],
                ['mayacalendar.long_count', mayaLongCount(days)],
                ['mayacalendar.tzolkin', mayaTzolkin(days)],
                ['mayacalendar.haab', mayaHaab(days)],
                ['mayacalendar.julian_day', '$day'],
                ['mayacalendar.gregorian', date(CalendarSystem.gregorian)],
                ['mayacalendar.julian', date(CalendarSystem.julian)],
              ],
              translatedColumns: const {0},
              sortTranslated: false,
            ),
          ),
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(MayaCalendarTool());
