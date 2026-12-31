/// Alle Teiler einer Zahl: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const divisorDefinition = ToolDefinition(
  id: 'divisor',
  aliases: [ToolAlias('Divisor_divisor')],
  titleKey: 'tool.divisor',
  descriptionKey: 'divisor.description',
  exampleKey: 'divisor.example',
  category: 'math',
  body: FormBody([
    FieldSpec(
      'number',
      'divisor.number',
      IntegerFieldKind(min: 1, max: 1000000000000),
      defaultValue: 1,
    ),
    FieldSpec('sums', 'crosstotals.show', FlagFieldKind(), defaultValue: true),
  ]),
  keywords: ['divisor.keywords'],
);
