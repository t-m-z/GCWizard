/// Punycode: Domains mit Umlauten und anderen Schriften: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const punycodeDefinition = ToolDefinition(
  id: 'punycode',
  aliases: [ToolAlias('Punycode_punycode')],
  titleKey: 'tool.punycode',
  descriptionKey: 'punycode.description',
  exampleKey: 'punycode.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'punycode.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['punycode.keywords'],
);
