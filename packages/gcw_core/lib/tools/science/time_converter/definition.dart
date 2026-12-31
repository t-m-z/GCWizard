/// Zeitangaben umrechnen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const timeConverterDefinition = ToolDefinition(
  id: 'time_converter',
  aliases: [ToolAlias('TimeConverter_time_converter')],
  titleKey: 'tool.time_converter',
  descriptionKey: 'time_converter.description',
  category: 'science',
  groups: ['group.dates'],
  body: FormBody([
    FieldSpec('weeks', 'dates.weeks', DecimalFieldKind(), defaultValue: 0.0),
    FieldSpec('days', 'dates.days', DecimalFieldKind(), defaultValue: 0.0),
    FieldSpec('hours', 'dates.hours', DecimalFieldKind(), defaultValue: 0.0),
    FieldSpec(
      'minutes',
      'dates.minutes',
      DecimalFieldKind(),
      defaultValue: 0.0,
    ),
    FieldSpec(
      'seconds',
      'dates.seconds',
      DecimalFieldKind(),
      defaultValue: 0.0,
    ),
  ]),
  keywords: ['time_converter.keywords'],
);
