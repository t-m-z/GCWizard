/// Kalenderwoche: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const datesCalendarWeekDefinition = ToolDefinition(
  id: 'dates_calendarweek',
  aliases: [ToolAlias('CalendarWeek_dates_calendarweek')],
  titleKey: 'tool.dates_calendarweek',
  descriptionKey: 'dates_calendarweek.description',
  category: 'science',
  codec: true,
  codecLabels: CodecLabels.week,
  groups: ['group.dates'],
  body: FormBody([
    FieldSpec(
      'date',
      'dates.date',
      DateTimeFieldKind(time: false),
      defaultValue: '2000-01-01',
      mode: 'encode',
    ),
    FieldSpec(
      'year',
      'dates.year',
      IntegerFieldKind(min: -5000, max: 5000),
      defaultValue: 2000,
      mode: 'decode',
    ),
    FieldSpec(
      'week',
      'dates_calendarweek.week',
      IntegerFieldKind(min: 1, max: 53),
      defaultValue: 1,
      mode: 'decode',
    ),
    FieldSpec(
      'system',
      'dates_calendarweek.system',
      ChoiceFieldKind([
        Choice('iso', 'dates_calendarweek.system_iso'),
        Choice('us', 'dates_calendarweek.system_us'),
      ]),
      defaultValue: 'iso',
    ),
  ]),
  keywords: ['dates_calendarweek.keywords'],
);
