/// Ganze Zufallszahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerIntegerDefinition = ToolDefinition(
  id: 'randomizer_integer',
  aliases: [ToolAlias('RandomizerInteger_randomizer_integer')],
  titleKey: 'tool.randomizer_integer',
  descriptionKey: 'randomizer_integer.description',
  category: 'misc',
  body: FormBody([
    FieldSpec(
      'count',
      'randomizer.count',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
    FieldSpec(
      'repeat',
      'randomizer.repeat',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'from',
      'randomizer_integer.from',
      IntegerFieldKind(min: -2147483648, max: 2147483647),
      defaultValue: 1,
    ),
    FieldSpec(
      'to',
      'randomizer_integer.to',
      IntegerFieldKind(min: -2147483648, max: 2147483647),
      defaultValue: 10,
    ),
    seedField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_integer.keywords'],
  groups: ['group.randomizer'],
);
