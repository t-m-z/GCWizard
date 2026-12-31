/// Maya-Kalender: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const mayaCalendarDefinition = ToolDefinition(
  id: 'mayacalendar',
  aliases: [ToolAlias('MayaCalendar_mayacalendar')],
  titleKey: 'tool.mayacalendar',
  descriptionKey: 'mayacalendar.description',
  exampleKey: 'mayacalendar.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.signs,
  body: FormBody([
    FieldSpec(
      'correlation',
      'mayacalendar.correlation',
      ChoiceFieldKind([
        Choice('thompson', 'mayacalendar.thompson'),
        Choice('smiley', 'mayacalendar.smiley'),
        Choice('weitzel', 'mayacalendar.weitzel'),
      ]),
      defaultValue: 'thompson',
    ),
    FieldSpec('number', 'mayacalendar.days', TextFieldKind(), mode: 'encode'),
    FieldSpec('segments', 'display.signs', DisplayFieldKind(), mode: 'decode'),
  ]),
  keywords: ['mayacalendar.keywords'],
);
