/// Zahlenchips aus „Die Siedler von Catan“: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const catanDefinition = ToolDefinition(
  id: 'catan',
  aliases: [ToolAlias('Catan_catan')],
  titleKey: 'tool.catan',
  descriptionKey: 'catan.description',
  category: 'games',
  body: FormBody([
    FieldSpec('input', 'catan.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'game',
      'catan.game',
      ChoiceFieldKind([
        Choice('base', 'catan.game_base'),
        Choice('expansion', 'catan.game_expansion'),
      ]),
      defaultValue: 'base',
    ),
  ]),
  keywords: ['catan.keywords'],
);
