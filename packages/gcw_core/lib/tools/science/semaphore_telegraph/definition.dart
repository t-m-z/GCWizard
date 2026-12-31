/// Winkeralphabet: Signale mit zwei Flaggen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const semaphoreTelegraphDefinition = ToolDefinition(
  id: 'semaphore_telegraph',
  aliases: [ToolAlias('SemaphoreTelegraph_symboltables_semaphore')],
  titleKey: 'tool.semaphore_telegraph',
  descriptionKey: 'semaphore_telegraph.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'telegraph.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'segments',
      'telegraph.signs',
      DisplayFieldKind(),
      mode: 'decode',
    ),
  ]),
  keywords: ['semaphore_telegraph.keywords'],
);
