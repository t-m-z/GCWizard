/// Text umkehren: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const reverseDefinition = ToolDefinition(
  id: 'reverse',
  aliases: [ToolAlias('Reverse_reverse')],
  titleKey: 'tool.reverse',
  descriptionKey: 'reverse.description',
  exampleKey: 'reverse.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'reverse.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'order',
      'reverse.order',
      ChoiceFieldKind([
        Choice('all', 'reverse.order_all'),
        Choice('blocks', 'reverse.order_blocks'),
        Choice('in_blocks', 'reverse.order_in_blocks'),
      ]),
      defaultValue: 'all',
    ),
  ]),
  keywords: ['reverse.keywords'],
);
