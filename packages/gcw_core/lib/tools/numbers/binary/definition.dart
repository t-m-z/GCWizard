/// Binärzahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const binaryDefinition = ToolDefinition(
  id: 'binary',
  aliases: [ToolAlias('Binary_binary')],
  titleKey: 'tool.binary',
  descriptionKey: 'binary.description',
  exampleKey: 'binary.example',
  category: 'numbers',
  codec: true,
  codecLabels: CodecLabels.binary,
  body: FormBody([
    FieldSpec('input', 'binary.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'length',
      'binary.length',
      IntegerFieldKind(min: 0, max: 1000),
      defaultValue: 8,
      mode: 'encode',
    ),
  ]),
  keywords: ['binary.keywords'],
);
