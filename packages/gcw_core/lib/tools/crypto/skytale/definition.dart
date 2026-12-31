/// Skytale: Text auf einem um einen Stab gewickelten Band: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const skytaleDefinition = ToolDefinition(
  id: 'skytale',
  aliases: [ToolAlias('Skytale_skytale')],
  titleKey: 'tool.skytale',
  descriptionKey: 'skytale.description',
  exampleKey: 'skytale.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'skytale.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'rows',
      'skytale.rows',
      IntegerFieldKind(min: 1, max: 9999),
      defaultValue: 2,
    ),
    FieldSpec(
      'width',
      'skytale.width',
      IntegerFieldKind(min: 1, max: 9999),
      defaultValue: 1,
    ),
    FieldSpec(
      'columns',
      'skytale.columns',
      IntegerFieldKind(min: 0, max: 9999),
      defaultValue: 0,
    ),
  ]),
  keywords: ['skytale.keywords'],
);
