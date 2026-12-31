/// Hühnersprache: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const chickenLanguageDefinition = ToolDefinition(
  id: 'chickenlanguage',
  aliases: [ToolAlias('ChickenLanguage_chickenlanguage')],
  titleKey: 'tool.chickenlanguage',
  descriptionKey: 'chickenlanguage.description',
  exampleKey: 'chickenlanguage.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'chickenlanguage.input', TextFieldKind(multiline: true)),
  ]),
  groups: ['group.language_games'],
  keywords: ['chickenlanguage.keywords'],
);
