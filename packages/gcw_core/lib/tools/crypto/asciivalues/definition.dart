/// ASCII und Unicode: Zeichen als Zahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const asciiValuesDefinition = ToolDefinition(
  id: 'asciivalues',
  aliases: [ToolAlias('ASCIIValues_asciivalues')],
  titleKey: 'tool.asciivalues',
  descriptionKey: 'asciivalues.description',
  exampleKey: 'asciivalues.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.codes,
  body: FormBody([
    FieldSpec('input', 'asciivalues.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'base',
      'asciivalues.base',
      ChoiceFieldKind([
        Choice('10', 'asciivalues.base_10'),
        Choice('2', 'asciivalues.base_2'),
        Choice('16', 'asciivalues.base_16'),
      ]),
      defaultValue: '10',
    ),
    FieldSpec(
      'digits',
      'asciivalues.digits',
      IntegerFieldKind(min: 0, max: 32),
      defaultValue: 0,
    ),
  ]),
  keywords: ['asciivalues.keywords'],
);
