/// Major-System: Wörter als Ziffern merken: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const majorSystemDefinition = ToolDefinition(
  id: 'major_system',
  aliases: [ToolAlias('MajorSystem_major_system')],
  titleKey: 'tool.major_system',
  descriptionKey: 'major_system.description',
  exampleKey: 'major_system.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'major_system.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'language',
      'major_system.language',
      ChoiceFieldKind([
        Choice('de', 'major_system.language_de'),
        Choice('en', 'major_system.language_en'),
        Choice('fr', 'major_system.language_fr'),
        Choice('pl', 'major_system.language_pl'),
      ]),
      defaultValue: 'de',
    ),
    FieldSpec(
      'capitalized_only',
      'major_system.capitalized_only',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['major_system.keywords'],
);
