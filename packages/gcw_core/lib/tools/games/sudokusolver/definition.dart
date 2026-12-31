/// Sudoku-Löser: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const sudokusolverDefinition = ToolDefinition(
  id: 'sudokusolver',
  aliases: [ToolAlias('SudokuSolver_sudokusolver')],
  titleKey: 'tool.sudokusolver',
  descriptionKey: 'sudokusolver.description',
  category: 'games',
  body: FormBody([
    FieldSpec('board', 'board.board', BoardFieldKind()),
    FieldSpec(
      'number',
      'board.number',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
  ]),
  keywords: ['sudokusolver.keywords'],
);
