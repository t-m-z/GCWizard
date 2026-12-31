/// Zufällige Farbe: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerColorDefinition = ToolDefinition(
  id: 'randomizer_color',
  aliases: [ToolAlias('RandomizerColor_randomizer_color')],
  titleKey: 'tool.randomizer_color',
  descriptionKey: 'randomizer_color.description',
  category: 'misc',
  groups: ['group.randomizer'],
  opensTools: ['colors'],
  body: FormBody([seedField]),
  keywords: ['randomizer.keywords', 'randomizer_color.keywords'],
);
