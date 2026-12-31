/// ADFGX und ADFGVX: Quadrat mit Spaltentausch: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const adfgvxDefinition = ToolDefinition(
  id: 'adfgvx',
  aliases: [ToolAlias('ADFGVX_adfgvx')],
  titleKey: 'tool.adfgvx',
  descriptionKey: 'adfgvx.description',
  exampleKey: 'adfgvx.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'adfgvx.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'labels',
      'adfgvx.labels',
      ChoiceFieldKind([
        Choice('adfgx', 'adfgvx.labels_adfgx'),
        Choice('adfgvx', 'adfgvx.labels_adfgvx'),
      ]),
      defaultValue: 'adfgx',
    ),
    FieldSpec('key', 'square.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'order',
      'square.order',
      ChoiceFieldKind([
        Choice('az09', 'square.order_az09'),
        Choice('za90', 'square.order_za90'),
        Choice('09az', 'square.order_09az'),
        Choice('90za', 'square.order_90za'),
      ]),
      defaultValue: 'za90',
    ),
    FieldSpec(
      'transposition',
      'adfgvx.transposition',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['adfgvx.keywords'],
);
