/// Polybios-Chiffre: Zeile und Spalte in einem Quadrat: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const polybiosDefinition = ToolDefinition(
  id: 'polybios',
  aliases: [ToolAlias('Polybios_polybios')],
  titleKey: 'tool.polybios',
  descriptionKey: 'polybios.description',
  exampleKey: 'polybios.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'polybios.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'square.key', TextFieldKind(), defaultValue: ''),
    squareOrderField,
    squareMergeField,
    FieldSpec(
      'rows',
      'polybios.rows',
      TextFieldKind(),
      defaultValue: '12345',
      swapWith: 'columns',
    ),
    FieldSpec('columns', 'polybios.columns', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['polybios.keywords'],
);
