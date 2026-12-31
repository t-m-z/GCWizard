/// Zeitdauern addieren und subtrahieren: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const datesTimeCalculatorDefinition = ToolDefinition(
  id: 'dates_timecalculator',
  aliases: [ToolAlias('TimeCalculator_dates_timecalculator')],
  titleKey: 'tool.dates_timecalculator',
  descriptionKey: 'dates_timecalculator.description',
  category: 'science',
  groups: ['group.dates'],
  body: FormBody([
    FieldSpec(
      'first',
      'dates_timecalculator.first',
      TextFieldKind(),
      defaultValue: '0:00:00:00',
    ),
    FieldSpec(
      'operation',
      'dates_timecalculator.operation',
      ChoiceFieldKind([
        Choice('add', 'dates_timecalculator.operation_add'),
        Choice('subtract', 'dates_timecalculator.operation_subtract'),
      ]),
      defaultValue: 'add',
    ),
    FieldSpec(
      'second',
      'dates_timecalculator.second',
      TextFieldKind(),
      defaultValue: '0:00:00:00',
    ),
  ]),
  keywords: ['dates_timecalculator.keywords'],
);
