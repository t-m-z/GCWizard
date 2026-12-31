/// IEEE 754: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ieee754Definition = ToolDefinition(
  id: 'ieee754',
  aliases: [ToolAlias('IEEE754_ieee754')],
  titleKey: 'tool.ieee754',
  descriptionKey: 'ieee754.description',
  exampleKey: 'ieee754.example',
  category: 'numbers',
  codec: true,
  codecLabels: CodecLabels.bits,
  body: FormBody([
    FieldSpec('input', 'ieee754.input', TextFieldKind()),
    FieldSpec(
      'bits',
      'ieee754.bits',
      ChoiceFieldKind([
        Choice('single', 'ieee754.bits_single'),
        Choice('double', 'ieee754.bits_double'),
      ]),
      defaultValue: 'single',
      mode: 'encode',
    ),
    FieldSpec(
      'endian',
      'ieee754.endian',
      ChoiceFieldKind([
        Choice('big', 'ieee754.endian_big'),
        Choice('little', 'ieee754.endian_little'),
      ]),
      defaultValue: 'big',
    ),
  ]),
  keywords: ['ieee754.keywords'],
);
