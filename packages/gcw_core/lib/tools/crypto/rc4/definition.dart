/// RC4: Stromchiffre: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rc4Definition = ToolDefinition(
  id: 'rc4',
  aliases: [ToolAlias('RC4_rc4')],
  titleKey: 'tool.rc4',
  descriptionKey: 'rc4.description',
  exampleKey: 'rc4.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'rc4.input', TextFieldKind(multiline: true)),
    byteCipherInputFormat,
    byteCipherKey,
    byteCipherKeyFormat,
    byteCipherOutputFormat,
  ]),
  keywords: ['rc4.keywords'],
);
