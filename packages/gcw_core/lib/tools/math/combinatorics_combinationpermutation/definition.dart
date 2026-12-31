/// Alle Auswahlen von Zeichen in allen Anordnungen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const combinatoricsCombinationPermutationDefinition = ToolDefinition(
  id: 'combinatorics_combinationpermutation',
  aliases: [
    ToolAlias('CombinationPermutation_combinatorics_combinationpermutation'),
  ],
  titleKey: 'tool.combinatorics_combinationpermutation',
  descriptionKey: 'combinatorics_combinationpermutation.description',
  exampleKey: 'combinatorics_combinationpermutation.example',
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
  keywords: ['combinatorics_combinationpermutation.keywords'],
);
