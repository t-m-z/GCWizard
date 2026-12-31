/// Morbit: je zwei Morsezeichen werden eine Ziffer: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const morbitDefinition = ToolDefinition(
  id: 'morbit',
  aliases: [ToolAlias('Morbit_morbit')],
  titleKey: 'tool.morbit',
  descriptionKey: 'morbit.description',
  exampleKey: 'morbit.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'morbit.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'morbit.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['morbit.keywords'],
);
