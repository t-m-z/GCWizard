/// Jägerzaun-Chiffre: Text im Zickzack über mehrere Latten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const railFenceDefinition = ToolDefinition(
  id: 'railfence',
  aliases: [ToolAlias('RailFence_railfence')],
  titleKey: 'tool.railfence',
  descriptionKey: 'railfence.description',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'railfence.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'key',
      'railfence.key',
      IntegerFieldKind(min: 2, max: 9999),
      defaultValue: 2,
    ),
    FieldSpec(
      'password',
      'railfence.password',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'offset',
      'railfence.offset',
      IntegerFieldKind(min: 0, max: 9999),
      defaultValue: 0,
    ),
  ]),
  keywords: ['railfence.keywords'],
);
