/// Bowling-Ergebnis aus den Würfen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const bowlingDefinition = ToolDefinition(
  id: 'bowling',
  aliases: [ToolAlias('Bowling_bowling')],
  titleKey: 'tool.bowling',
  descriptionKey: 'bowling.description',
  category: 'games',
  body: FormBody([
    FieldSpec('rolls', 'bowling.rolls', TextFieldKind()),
    FieldSpec(
      'handicap',
      'bowling.handicap',
      IntegerFieldKind(min: 0, max: 100),
      defaultValue: 0,
    ),
  ]),
  keywords: ['bowling.keywords'],
);
