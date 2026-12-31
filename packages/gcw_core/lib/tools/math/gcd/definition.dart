/// Größter gemeinsamer Teiler: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const gcdDefinition = ToolDefinition(
  id: 'gcd',
  aliases: [ToolAlias('GCD_gcd')],
  titleKey: 'tool.gcd',
  descriptionKey: 'gcd.description',
  exampleKey: 'gcd.example',
  category: 'math',
  body: FormBody([
    FieldSpec('numbers', 'gcd.numbers', TextFieldKind(multiline: true)),
  ]),
  keywords: ['gcd.keywords'],
);
