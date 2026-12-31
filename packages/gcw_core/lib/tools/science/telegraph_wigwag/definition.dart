/// Wigwag: Signale mit einer Flagge: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const wigwagDefinition = ToolDefinition(
  id: 'telegraph_wigwag',
  aliases: [ToolAlias('WigWagSemaphoreTelegraph_telegraph_wigwag')],
  titleKey: 'tool.telegraph_wigwag',
  descriptionKey: 'telegraph_wigwag.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'telegraph_wigwag.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'code',
      'telegraph_wigwag.code',
      ChoiceFieldKind([
        Choice('original', 'telegraph_wigwag.original'),
        Choice('general_1860', 'telegraph_wigwag.general_1860'),
        Choice('general_1872', 'telegraph_wigwag.general_1872'),
      ]),
      defaultValue: 'general_1872',
    ),
  ]),
  keywords: ['telegraph_wigwag.keywords'],
);
