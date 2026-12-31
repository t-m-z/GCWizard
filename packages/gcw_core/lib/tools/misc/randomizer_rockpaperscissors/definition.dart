/// Schere, Stein, Papier: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerRockpaperscissorsDefinition = ToolDefinition(
  id: 'randomizer_rockpaperscissors',
  aliases: [
    ToolAlias('RandomizerRockPaperScissors_randomizer_rockpaperscissors'),
  ],
  titleKey: 'tool.randomizer_rockpaperscissors',
  descriptionKey: 'randomizer_rockpaperscissors.description',
  category: 'misc',
  groups: ['group.randomizer'],
  body: FormBody([
    FieldSpec(
      'count',
      'randomizer.count',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
    FieldSpec(
      'version',
      'randomizer_rockpaperscissors.version',
      ChoiceFieldKind([
        Choice('original', 'randomizer_rockpaperscissors.original'),
        Choice('spock', 'randomizer_rockpaperscissors.with_spock'),
      ]),
      defaultValue: 'original',
    ),
    seedField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_rockpaperscissors.keywords'],
);
