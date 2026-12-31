/// Räubersprache: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const robberLanguageDefinition = ToolDefinition(
  id: 'robberlanguage',
  aliases: [ToolAlias('RobberLanguage_robberlanguage')],
  titleKey: 'tool.robberlanguage',
  descriptionKey: 'robberlanguage.description',
  exampleKey: 'robberlanguage.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'robberlanguage.input', TextFieldKind(multiline: true)),
  ]),
  groups: ['group.language_games'],
  keywords: ['robberlanguage.keywords'],
);
