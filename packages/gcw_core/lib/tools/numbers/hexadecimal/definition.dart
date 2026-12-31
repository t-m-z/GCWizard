/// Hexadezimalzahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hexadecimalDefinition = ToolDefinition(
  id: 'hexadecimal',
  aliases: [ToolAlias('Hexadecimal_hexadecimal')],
  titleKey: 'tool.hexadecimal',
  descriptionKey: 'hexadecimal.description',
  exampleKey: 'hexadecimal.example',
  category: 'numbers',
  codec: true,
  codecLabels: CodecLabels.hex,
  body: FormBody([
    FieldSpec('input', 'hexadecimal.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'length',
      'hexadecimal.length',
      IntegerFieldKind(min: 0, max: 1000),
      defaultValue: 2,
      mode: 'encode',
    ),
  ]),
  keywords: ['hexadecimal.keywords'],
);
