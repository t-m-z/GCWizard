/// Windstärke nach Beaufort: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const beaufortDefinition = ToolDefinition(
  id: 'beaufort',
  aliases: [ToolAlias('Beaufort_beaufort')],
  titleKey: 'tool.beaufort',
  descriptionKey: 'beaufort.description',
  exampleKey: 'beaufort.example',
  category: 'science',
  groups: ['group.weather'],
  body: FormBody([
    FieldSpec(
      'direction',
      'beaufort.direction',
      ChoiceFieldKind([
        Choice('to', 'beaufort.direction_to'),
        Choice('from', 'beaufort.direction_from'),
      ]),
      defaultValue: 'to',
    ),
    FieldSpec(
      'value',
      'beaufort.value',
      DecimalFieldKind(),
      defaultValue: 42.0,
    ),
    FieldSpec(
      'unit',
      'weather.wind_unit',
      UnitFieldKind(category: 'velocity'),
      defaultValue: 'knot',
    ),
  ]),
  keywords: ['beaufort.keywords'],
);
