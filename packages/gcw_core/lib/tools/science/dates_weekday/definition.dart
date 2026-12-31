/// Wochentag eines Datums: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const datesWeekdayDefinition = ToolDefinition(
  id: 'dates_weekday',
  aliases: [ToolAlias('Weekday_dates_weekday')],
  titleKey: 'tool.dates_weekday',
  descriptionKey: 'dates_weekday.description',
  category: 'science',
  groups: ['group.dates'],
  body: FormBody([
    FieldSpec(
      'date',
      'dates.date',
      DateTimeFieldKind(time: false),
      defaultValue: '2000-01-01',
    ),
  ]),
  keywords: ['dates_weekday.keywords'],
);
