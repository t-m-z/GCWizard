/// Zahlenpyramide: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Mehr Reihen wären auf dem Handy nicht mehr zu lesen.
const maxPyramidRows = 20;

const numberPyramidDefinition = ToolDefinition(
  id: 'numberpyramidsolver',
  aliases: [ToolAlias('NumberPyramidSolver_numberpyramidsolver')],
  titleKey: 'tool.numberpyramidsolver',
  descriptionKey: 'numberpyramidsolver.description',
  category: 'games',
  body: FormBody([
    FieldSpec(
      'rows',
      'numberpyramidsolver.rows',
      IntegerFieldKind(min: 2, max: maxPyramidRows),
      defaultValue: 3,
    ),
    FieldSpec('board', 'numberpyramidsolver.board', BoardFieldKind()),
    FieldSpec(
      'number',
      'board.number',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
  ]),
  keywords: ['numberpyramidsolver.keywords'],
);
