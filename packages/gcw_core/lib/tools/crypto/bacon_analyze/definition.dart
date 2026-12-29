/// Bacon-Chiffre in einem Text suchen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const baconAnalyzeDefinition = ToolDefinition(
  id: 'bacon_analyze',
  aliases: [ToolAlias('BaconAnalyze_bacon_analyze')],
  titleKey: 'tool.bacon_analyze',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'bacon_analyze.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'alphabet',
      'bacon_analyze.alphabet',
      ChoiceFieldKind([
        Choice('original', 'bacon_analyze.alphabet_original'),
        Choice('full', 'bacon_analyze.alphabet_full'),
      ]),
      defaultValue: 'original',
    ),
    FieldSpec(
      'swapped',
      'bacon_analyze.swapped',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['bacon_analyze.keywords'],
);
