/// Pollux: jedes Morsezeichen wird eine von mehreren Ziffern: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const polluxDefinition = ToolDefinition(
  id: 'pollux',
  aliases: [ToolAlias('Pollux_pollux')],
  titleKey: 'tool.pollux',
  descriptionKey: 'pollux.description',
  exampleKey: 'pollux.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'pollux.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'pollux.key', TextFieldKind(), defaultValue: ''),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['pollux.keywords'],
);
