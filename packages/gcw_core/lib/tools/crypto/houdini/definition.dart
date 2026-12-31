/// Houdini-Code: Wörter der Bühnenshow für 1 bis 10 oder A bis J: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const houdiniDefinition = ToolDefinition(
  id: 'houdini',
  aliases: [ToolAlias('Houdini_houdini')],
  titleKey: 'tool.houdini',
  descriptionKey: 'houdini.description',
  exampleKey: 'houdini.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'houdini.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'target',
      'houdini.target',
      ChoiceFieldKind([
        Choice('numbers', 'houdini.target_numbers'),
        Choice('letters', 'houdini.target_letters'),
      ]),
      defaultValue: 'numbers',
    ),
  ]),
  keywords: ['houdini.keywords'],
);
