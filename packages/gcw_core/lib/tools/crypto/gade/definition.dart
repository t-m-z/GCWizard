/// Gade: Ziffern sortiert auf Buchstaben verteilt: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const gadeDefinition = ToolDefinition(
  id: 'gade',
  aliases: [ToolAlias('Gade_gade')],
  titleKey: 'tool.gade',
  descriptionKey: 'gade.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'gade.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'type',
      'gade.type',
      ChoiceFieldKind([
        Choice('gade', 'gade.type_gade'),
        Choice('edag', 'gade.type_edag'),
        Choice('lowe', 'gade.type_lowe'),
        Choice('ewol', 'gade.type_ewol'),
      ]),
      defaultValue: 'gade',
    ),
    FieldSpec(
      'letter_values',
      'gade.letter_values',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec('formula', 'gade.formula', TextFieldKind(), defaultValue: ''),
  ]),
  opensTools: ['formulasolver'],
  keywords: ['gade.keywords'],
);
