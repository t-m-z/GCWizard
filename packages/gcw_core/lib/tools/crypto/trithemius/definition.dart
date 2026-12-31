/// Trithemius-Chiffre, Vigenère mit dem Alphabet als Schlüssel: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const trithemiusDefinition = ToolDefinition(
  id: 'trithemius',
  aliases: [ToolAlias('Trithemius_trithemius')],
  titleKey: 'tool.trithemius',
  descriptionKey: 'trithemius.description',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'trithemius.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'first_value',
      'trithemius.first_value',
      IntegerFieldKind(min: -999999, max: 999999),
      defaultValue: 0,
    ),
  ]),
  keywords: ['trithemius.keywords'],
);
