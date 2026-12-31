/// Kaprekars Verfahren bis zur 6174: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const kaprekarDefinition = ToolDefinition(
  id: 'kaprekar',
  aliases: [ToolAlias('Kaprekar_kaprekar')],
  titleKey: 'tool.kaprekar',
  descriptionKey: 'kaprekar.description',
  exampleKey: 'kaprekar.example',
  category: 'math',
  body: FormBody([
    FieldSpec(
      'number',
      'kaprekar.number',
      IntegerFieldKind(min: 1, max: 9999),
      defaultValue: 1000,
    ),
  ]),
  keywords: ['kaprekar.keywords'],
);
