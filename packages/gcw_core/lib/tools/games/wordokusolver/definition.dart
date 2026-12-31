/// Wordoku-Löser: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const wordokusolverDefinition = ToolDefinition(
  id: 'wordokusolver',
  aliases: [ToolAlias('WordokuSolver_wordokusolver')],
  titleKey: 'tool.wordokusolver',
  descriptionKey: 'wordokusolver.description',
  category: 'games',
  body: FormBody([
    FieldSpec('board', 'board.board', BoardFieldKind()),
    FieldSpec(
      'letters',
      'wordokusolver.letters',
      TextFieldKind(),
      defaultValue: 'ABCDEFGHI',
    ),
    FieldSpec(
      'number',
      'board.number',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
  ]),
  keywords: ['wordokusolver.keywords'],
);
