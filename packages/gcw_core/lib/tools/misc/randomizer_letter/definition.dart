/// Zufallsbuchstaben: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerLetterDefinition = ToolDefinition(
  id: 'randomizer_letter',
  aliases: [ToolAlias('RandomizerLetter_randomizer_letter')],
  titleKey: 'tool.randomizer_letter',
  descriptionKey: 'randomizer_letter.description',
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
      'alphabet',
      'randomizer_letter.alphabet',
      ChoiceFieldKind([
        Choice('az', 'randomizer_letter.alphabet_az'),
        Choice('de', 'randomizer_letter.alphabet_de'),
        Choice('da', 'randomizer_letter.alphabet_da'),
        Choice('fr', 'randomizer_letter.alphabet_fr'),
        Choice('es', 'randomizer_letter.alphabet_es'),
        Choice('pl', 'randomizer_letter.alphabet_pl'),
        Choice('el', 'randomizer_letter.alphabet_el'),
        Choice('ru', 'randomizer_letter.alphabet_ru'),
      ]),
      defaultValue: 'az',
    ),
    FieldSpec(
      'case',
      'randomizer_letter.case',
      ChoiceFieldKind([
        Choice('small', 'randomizer_letter.case_small'),
        Choice('capital', 'randomizer_letter.case_capital'),
        Choice('both', 'randomizer_letter.case_both'),
      ]),
      defaultValue: 'capital',
    ),
    seedField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_letter.keywords'],
  groups: ['group.randomizer'],
);
