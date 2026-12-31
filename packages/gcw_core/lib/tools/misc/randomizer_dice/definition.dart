/// Würfel werfen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerDiceDefinition = ToolDefinition(
  id: 'randomizer_dice',
  aliases: [ToolAlias('RandomizerDice_randomizer_dice')],
  titleKey: 'tool.randomizer_dice',
  descriptionKey: 'randomizer_dice.description',
  category: 'misc',
  body: FormBody([
    FieldSpec(
      'count',
      'randomizer.count',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
    FieldSpec(
      'sides',
      'randomizer_dice.sides',
      ChoiceFieldKind([
        Choice('d4', 'randomizer_dice.d4'),
        Choice('d6', 'randomizer_dice.d6'),
        Choice('d8', 'randomizer_dice.d8'),
        Choice('d10', 'randomizer_dice.d10'),
        Choice('d12', 'randomizer_dice.d12'),
        Choice('d20', 'randomizer_dice.d20'),
      ]),
      defaultValue: 'd6',
    ),
    seedField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_dice.keywords'],
  groups: ['group.randomizer'],
);
