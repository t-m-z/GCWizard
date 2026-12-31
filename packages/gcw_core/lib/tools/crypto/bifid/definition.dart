/// Bifid-Chiffre: Quadrat mit Transposition: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const bifidDefinition = ToolDefinition(
  id: 'bifid',
  aliases: [ToolAlias('Bifid_bifid')],
  titleKey: 'tool.bifid',
  descriptionKey: 'bifid.description',
  exampleKey: 'bifid.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'bifid.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'square.key', TextFieldKind(), defaultValue: ''),
    squareOrderField,
    FieldSpec(
      'size',
      'bifid.size',
      ChoiceFieldKind([
        Choice('5', 'bifid.size_5'),
        Choice('6', 'bifid.size_6'),
      ]),
      defaultValue: '5',
    ),
    squareMergeField,
  ]),
  keywords: ['bifid.keywords'],
);
