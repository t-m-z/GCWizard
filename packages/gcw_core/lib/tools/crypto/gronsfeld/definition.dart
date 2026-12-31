/// Gronsfeld-Chiffre, Vigenère mit Ziffern als Schlüssel: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const gronsfeldDefinition = ToolDefinition(
  id: 'gronsfeld',
  aliases: [ToolAlias('Gronsfeld_gronsfeld')],
  titleKey: 'tool.gronsfeld',
  descriptionKey: 'gronsfeld.description',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'gronsfeld.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'gronsfeld.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'variant',
      'gronsfeld.variant',
      ChoiceFieldKind([
        Choice('repeat', 'gronsfeld.variant_repeat'),
        Choice('autokey', 'gronsfeld.variant_autokey'),
      ]),
      defaultValue: 'repeat',
    ),
    FieldSpec(
      'first_value',
      'gronsfeld.first_value',
      IntegerFieldKind(min: -999999, max: 999999),
      defaultValue: 0,
    ),
  ]),
  keywords: ['gronsfeld.keywords'],
);
