/// Trifid-Chiffre: drei Quadrate mit je 3x3 Feldern: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const trifidDefinition = ToolDefinition(
  id: 'trifid',
  aliases: [ToolAlias('Trifid_trifid')],
  titleKey: 'tool.trifid',
  descriptionKey: 'trifid.description',
  exampleKey: 'trifid.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'trifid.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'square.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'order',
      'trifid.order',
      ChoiceFieldKind([
        Choice('az', 'trifid.order_az'),
        Choice('za', 'trifid.order_za'),
      ]),
      defaultValue: 'az',
    ),
    FieldSpec(
      'block',
      'trifid.block',
      IntegerFieldKind(min: 2, max: 9999),
      defaultValue: 4,
    ),
  ]),
  keywords: ['trifid.keywords'],
);
