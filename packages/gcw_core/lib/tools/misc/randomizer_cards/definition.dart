/// Karten ziehen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerCardsDefinition = ToolDefinition(
  id: 'randomizer_cards',
  aliases: [ToolAlias('RandomizerCards_randomizer_cards')],
  titleKey: 'tool.randomizer_cards',
  descriptionKey: 'randomizer_cards.description',
  category: 'misc',
  groups: ['group.randomizer'],
  body: FormBody([
    FieldSpec(
      'deck',
      'randomizer_cards.deck',
      ChoiceFieldKind([
        Choice('cards_32', 'randomizer_cards.cards_32'),
        Choice('cards_52', 'randomizer_cards.cards_52'),
        Choice('cards_110', 'randomizer_cards.cards_110'),
      ]),
      defaultValue: 'cards_52',
    ),
    FieldSpec(
      'count',
      'randomizer_cards.count',
      IntegerFieldKind(min: 1, max: 110),
      defaultValue: 1,
    ),
    FieldSpec(
      'draws',
      'randomizer_cards.draws',
      IntegerFieldKind(min: 1, max: 110),
      defaultValue: 1,
    ),
    seedField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_cards.keywords'],
);
