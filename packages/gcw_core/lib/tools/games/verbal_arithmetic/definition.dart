/// Wortarithmetik und Symbolmatrix: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const verbalArithmeticDefinition = ToolDefinition(
  id: 'verbal_arithmetic',
  aliases: [ToolAlias('VerbalArithmetic_verbal_arithmetic')],
  titleKey: 'tool.verbal_arithmetic',
  descriptionKey: 'verbal_arithmetic.description',
  category: 'games',
  body: FormBody([
    FieldSpec(
      'kind',
      'verbal_arithmetic.kind',
      ChoiceFieldKind([
        Choice('letters', 'verbal_arithmetic.letters'),
        Choice('words', 'verbal_arithmetic.words'),
      ]),
      defaultValue: 'letters',
    ),
    FieldSpec(
      'equations',
      'verbal_arithmetic.equations',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'leading_zeros',
      'verbal_arithmetic.leading_zeros',
      FlagFieldKind(),
      defaultValue: false,
      when: ShowWhen('kind', {'letters'}),
    ),
    FieldSpec(
      'largest',
      'verbal_arithmetic.largest',
      IntegerFieldKind(min: 0, max: 99999),
      defaultValue: 0,
      when: ShowWhen('kind', {'words'}),
    ),
    FieldSpec(
      'number',
      'board.number',
      IntegerFieldKind(min: 1, max: 100),
      defaultValue: 1,
    ),
    FieldSpec(
      'formula',
      'verbal_arithmetic.formula',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['verbal_arithmetic.keywords'],
);
