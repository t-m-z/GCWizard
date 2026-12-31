/// Gray-Code: Metadaten (TOOL-002). Benachbarte Zahlen unterscheiden sich in einem Bit.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const grayDecimal = 'decimal';
const grayBinary = 'binary';

const grayDefinition = ToolDefinition(
  id: 'gray',
  aliases: [ToolAlias('Gray_gray')],
  titleKey: 'tool.gray',
  descriptionKey: 'gray.description',
  exampleKey: 'gray.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'gray.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'base',
      'gray.base',
      ChoiceFieldKind([
        Choice(grayDecimal, 'gray.decimal'),
        Choice(grayBinary, 'gray.binary'),
      ]),
      defaultValue: grayDecimal,
    ),
  ]),
  keywords: ['gray.keywords'],
);
