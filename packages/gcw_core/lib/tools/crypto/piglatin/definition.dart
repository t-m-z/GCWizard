/// Pig Latin: Anfang des Worts ans Ende, dazu „ay“: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const pigLatinDefinition = ToolDefinition(
  id: 'piglatin',
  aliases: [ToolAlias('PigLatin_piglatin')],
  titleKey: 'tool.piglatin',
  descriptionKey: 'piglatin.description',
  exampleKey: 'piglatin.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'piglatin.input', TextFieldKind(multiline: true)),
  ]),
  groups: ['group.language_games'],
  keywords: ['piglatin.keywords'],
);
