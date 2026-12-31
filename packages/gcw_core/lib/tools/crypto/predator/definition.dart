/// Schrift aus dem Film „Predator“: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const predatorDefinition = ToolDefinition(
  id: 'predator',
  aliases: [ToolAlias('Predator_predator')],
  titleKey: 'tool.predator',
  descriptionKey: 'predator.description',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'telegraph.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec('segments', 'display.signs', DisplayFieldKind(), mode: 'decode'),
  ]),
  keywords: ['predator.keywords'],
);
