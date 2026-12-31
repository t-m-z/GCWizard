/// Töne als Gitarrengriffe und zurück: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const guitarstringsDefinition = ToolDefinition(
  id: 'guitarstrings',
  aliases: [ToolAlias('GuitarStrings_guitarstrings')],
  titleKey: 'tool.guitarstrings',
  descriptionKey: 'guitarstrings.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'guitarstrings.input', TextFieldKind(multiline: true)),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['guitarstrings.keywords'],
);
