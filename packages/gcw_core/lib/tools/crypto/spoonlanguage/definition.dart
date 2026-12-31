/// Löffelsprache: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const spoonLanguageDefinition = ToolDefinition(
  id: 'spoonlanguage',
  aliases: [ToolAlias('SpoonLanguage_spoonlanguage')],
  titleKey: 'tool.spoonlanguage',
  descriptionKey: 'spoonlanguage.description',
  exampleKey: 'spoonlanguage.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'spoonlanguage.input', TextFieldKind(multiline: true)),
  ]),
  groups: ['group.language_games'],
  keywords: ['spoonlanguage.keywords'],
);
