/// Der wievielte Tag im Jahr: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const datesDayOfTheYearDefinition = ToolDefinition(
  id: 'dates_day_of_the_year',
  aliases: [ToolAlias('DayOfTheYear_dates_day_of_the_year')],
  titleKey: 'tool.dates_day_of_the_year',
  descriptionKey: 'dates_day_of_the_year.description',
  category: 'science',
  codec: true,
  codecLabels: CodecLabels.day,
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
      'day',
      'dates_day_of_the_year.day',
      IntegerFieldKind(min: 0, max: 9999),
      defaultValue: 1,
      mode: 'decode',
    ),
  ]),
  keywords: ['dates_day_of_the_year.keywords'],
);
