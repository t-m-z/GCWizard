/// Alle Anordnungen von Zeichen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const combinatoricsPermutationDefinition = ToolDefinition(
  id: 'combinatorics_permutation',
  aliases: [ToolAlias('Permutation_combinatorics_permutation')],
  titleKey: 'tool.combinatorics_permutation',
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
  keywords: ['combinatorics_permutation.keywords'],
);
