/// Gespreiztes Schachbrett (Straddling Checkerboard): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const straddlingCheckerboardDefinition = ToolDefinition(
  id: 'straddlingcheckerboard',
  aliases: [ToolAlias('StraddlingCheckerboard_straddlingcheckerboard')],
  titleKey: 'tool.straddlingcheckerboard',
  descriptionKey: 'straddlingcheckerboard.description',
  exampleKey: 'straddlingcheckerboard.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'straddlingcheckerboard.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'key',
      'straddlingcheckerboard.key',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'digits',
      'straddlingcheckerboard.digits',
      ChoiceFieldKind([
        Choice('escape', 'straddlingcheckerboard.digits_escape'),
        Choice('row', 'straddlingcheckerboard.digits_row'),
      ]),
      defaultValue: 'escape',
    ),
    FieldSpec(
      'alphabet',
      'straddlingcheckerboard.alphabet',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'order',
      'straddlingcheckerboard.order',
      ChoiceFieldKind([
        Choice('az', 'straddlingcheckerboard.order_az'),
        Choice('za', 'straddlingcheckerboard.order_za'),
      ]),
      defaultValue: 'az',
    ),
    FieldSpec(
      'columns',
      'straddlingcheckerboard.columns',
      TextFieldKind(),
      defaultValue: '0123456789',
    ),
  ]),
  keywords: ['straddlingcheckerboard.keywords'],
);
