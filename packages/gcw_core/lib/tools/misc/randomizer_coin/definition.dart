/// Münze werfen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerCoinDefinition = ToolDefinition(
  id: 'randomizer_coin',
  aliases: [ToolAlias('RandomizerCoin_randomizer_coin')],
  titleKey: 'tool.randomizer_coin',
  descriptionKey: 'randomizer_coin.description',
  category: 'misc',
  groups: ['group.randomizer'],
  body: FormBody([
    FieldSpec(
      'count',
      'randomizer.count',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
    seedField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_coin.keywords'],
);
