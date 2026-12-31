/// Bacon-Chiffre: Buchstaben als Gruppen aus A und B: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const baconDefinition = ToolDefinition(
  id: 'bacon',
  aliases: [ToolAlias('Bacon_bacon')],
  titleKey: 'tool.bacon',
  descriptionKey: 'bacon.description',
  exampleKey: 'bacon.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'bacon.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'alphabet',
      'bacon.alphabet',
      ChoiceFieldKind([
        Choice('original', 'bacon.alphabet_original'),
        Choice('full', 'bacon.alphabet_full'),
      ]),
      defaultValue: 'original',
    ),
    FieldSpec(
      'signs',
      'bacon.signs',
      ChoiceFieldKind([
        Choice('ab', 'bacon.signs_ab'),
        Choice('01', 'bacon.signs_01'),
      ]),
      defaultValue: 'ab',
    ),
    FieldSpec('swapped', 'bacon.swapped', FlagFieldKind(), defaultValue: false),
  ]),
  keywords: ['bacon.keywords'],
);
