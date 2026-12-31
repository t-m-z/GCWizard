/// Anzahl der Tage zwischen zwei Daten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const datesDayCalculatorDefinition = ToolDefinition(
  id: 'dates_daycalculator',
  aliases: [ToolAlias('DayCalculator_dates_daycalculator')],
  titleKey: 'tool.dates_daycalculator',
  descriptionKey: 'dates_daycalculator.description',
  category: 'science',
  groups: ['group.dates'],
  body: FormBody([
    FieldSpec(
      'start',
      'dates_daycalculator.start',
      DateTimeFieldKind(time: false),
      defaultValue: '2000-01-01',
    ),
    FieldSpec(
      'end',
      'dates_daycalculator.end',
      DateTimeFieldKind(time: false),
      defaultValue: '2000-12-31',
    ),
    FieldSpec(
      'count_start',
      'dates_daycalculator.count_start',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'count_end',
      'dates_daycalculator.count_end',
      FlagFieldKind(),
      defaultValue: true,
    ),
  ]),
  keywords: ['dates_daycalculator.keywords'],
);
