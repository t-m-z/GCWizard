/// One-Time-Pad: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const oneTimePadDefinition = ToolDefinition(
  id: 'onetimepad',
  aliases: [
    ToolAlias('OneTimePad_onetimepad'),
    ToolAlias('otp'),
    ToolAlias('one_time_pad'),
  ],
  titleKey: 'tool.onetimepad',
  descriptionKey: 'onetimepad.description',
  exampleKey: 'onetimepad.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'onetimepad.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'onetimepad.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'first_value',
      'onetimepad.first_value',
      IntegerFieldKind(min: -999999, max: 999999),
      defaultValue: 1,
    ),
  ]),
  keywords: ['onetimepad.keywords'],
);
