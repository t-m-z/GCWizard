/// Judoon: Laute der Außerirdischen aus „Doctor Who“: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const judoonDefinition = ToolDefinition(
  id: 'judoon',
  aliases: [ToolAlias('Judoon_judoon')],
  titleKey: 'tool.judoon',
  descriptionKey: 'judoon.description',
  exampleKey: 'judoon.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'judoon.input', TextFieldKind(multiline: true)),
  ]),
  groups: ['group.language_games'],
  keywords: ['judoon.keywords'],
);
