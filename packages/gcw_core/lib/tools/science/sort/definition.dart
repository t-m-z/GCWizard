/// Zeichen, Wörter oder Zeilen sortieren: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const sortDefinition = ToolDefinition(
  id: 'sort',
  aliases: [ToolAlias('Sort_sort')],
  titleKey: 'tool.sort',
  descriptionKey: 'sort.description',
  category: 'science',
  body: FormBody([
    FieldSpec('input', 'sort.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'type',
      'sort.type',
      ChoiceFieldKind([
        Choice('characters', 'sort.type_characters'),
        Choice('words', 'sort.type_words'),
        Choice('lines', 'sort.type_lines'),
        Choice('characters_in_words', 'sort.type_characters_in_words'),
      ]),
      defaultValue: 'characters',
    ),
    FieldSpec(
      'case_sensitive',
      'sort.case_sensitive',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'descending',
      'sort.descending',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec('details', 'sort.details', FlagFieldKind(), defaultValue: false),
  ]),
  keywords: ['sort.keywords'],
);
