/// Zufällige Kommazahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerDoubleDefinition = ToolDefinition(
  id: 'randomizer_double',
  aliases: [ToolAlias('RandomizerDouble_randomizer_double')],
  titleKey: 'tool.randomizer_double',
  descriptionKey: 'randomizer_double.description',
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
      'from',
      'randomizer_double.from',
      DecimalFieldKind(),
      defaultValue: 0.0,
    ),
    FieldSpec(
      'to',
      'randomizer_double.to',
      DecimalFieldKind(),
      defaultValue: 10.0,
    ),
    seedField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_double.keywords'],
);
