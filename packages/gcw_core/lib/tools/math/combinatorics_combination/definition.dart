/// Alle Auswahlen von Zeichen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const combinatoricsCombinationDefinition = ToolDefinition(
  id: 'combinatorics_combination',
  aliases: [ToolAlias('Combination_combinatorics_combination')],
  titleKey: 'tool.combinatorics_combination',
  category: 'math',
  groups: ['group.combinatorics'],
  body: FormBody([
    FieldSpec('input', 'combinatorics.input', TextFieldKind()),
    FieldSpec(
      'duplicates',
      'combinatorics.duplicates',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['combinatorics_combination.keywords'],
);
