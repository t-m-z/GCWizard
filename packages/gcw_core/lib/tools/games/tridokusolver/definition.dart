/// Tridoku-Löser: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const tridokusolverDefinition = ToolDefinition(
  id: 'tridokusolver',
  aliases: [ToolAlias('TridokuSolver_tridokusolver')],
  titleKey: 'tool.tridokusolver',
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
  keywords: ['tridokusolver.keywords'],
);
